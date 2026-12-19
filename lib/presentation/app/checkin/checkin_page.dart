import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_gradients.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/utils/image_url.dart';
import 'package:lumi_pass/common/widget/base_app_bar.dart';
import 'package:lumi_pass/common/widget/common_button.dart';
import 'package:lumi_pass/common/widget/error_view.dart';
import 'package:lumi_pass/data/api_model/checkin/checkin_models.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:lumi_pass/domain/repo/checkin/checkin_api.dart';

/// What a centre's QR opens: the branch, and this parent's tickets there.
///
/// Today's tickets carry "I'm here", which marks the ticket attended — the
/// parent's word, recorded as a self check-in so the centre can tell it from
/// a staff mark. Upcoming tickets are listed so a parent who scanned on the
/// wrong day sees why there is nothing to tap.
@RoutePage()
class CheckinPage extends StatefulWidget {
  const CheckinPage({super.key, @PathParam('id') required this.branchId});

  final String branchId;

  @override
  State<CheckinPage> createState() => _CheckinPageState();
}

class _CheckinPageState extends State<CheckinPage> {
  CheckinBranchData? _data;
  bool _loading = true;
  bool _notFound = false;
  bool _failed = false;
  String? _checkingIn;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
      _notFound = false;
    });
    try {
      final res = await getIt<CheckinApi>().forBranch(widget.branchId);
      final body = (res.data as Map).cast<String, dynamic>();
      final data = CheckinBranchData.fromJson(
          (body['data'] as Map).cast<String, dynamic>());
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final status = e is DioException ? e.response?.statusCode : null;
      setState(() {
        _loading = false;
        _notFound = status == 404;
        _failed = status != 404;
      });
    }
  }

  Future<void> _checkIn(CheckinTicket ticket) async {
    setState(() => _checkingIn = ticket.id);
    try {
      await getIt<CheckinApi>().checkIn(ticket.id, widget.branchId);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      final data = _data!;
      setState(() {
        _data = CheckinBranchData(
          today: data.today,
          branch: data.branch,
          tickets: [
            for (final t in data.tickets)
              t.id == ticket.id ? t.markedAttended(DateTime.now()) : t,
          ],
        );
      });
    } catch (e) {
      if (!mounted) return;
      final status = e is DioException ? e.response?.statusCode : null;
      if (status == 409 || status == 400) {
        // Someone (the centre, or this phone a moment ago) already decided —
        // show what the server holds rather than guessing.
        await _load();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('checkin_failed'.tr()),
          backgroundColor: AppColors.error,
        ));
      }
    } finally {
      if (mounted) setState(() => _checkingIn = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.scaffoldBg,
      appBar: BaseAppBar(title: 'checkin_title'.tr()),
      body: _body(c),
    );
  }

  Widget _body(AppColorScheme c) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.brandPurple),
      );
    }
    if (_notFound) {
      return _Message(c: c, text: 'checkin_branch_not_found'.tr());
    }
    if (_failed || _data == null) return ErrorView(retry: _load);

    final data = _data!;
    final todays = data.todays;
    final upcoming = data.upcoming;

    return RefreshIndicator(
      color: AppColors.brandPurple,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
            16.w, 8.h, 16.w, MediaQuery.of(context).viewPadding.bottom + 24.h),
        children: [
          _BranchHeader(c: c, branch: data.branch),
          24.verticalSpace,
          if (todays.isEmpty)
            _Message(
              c: c,
              text: data.tickets.isEmpty
                  ? 'checkin_no_tickets'.tr()
                  : 'checkin_no_tickets_today'.tr(),
              inline: true,
            )
          else ...[
            _SectionLabel(c: c, text: 'checkin_today'.tr()),
            10.verticalSpace,
            for (final t in todays) ...[
              _TicketCard(
                c: c,
                ticket: t,
                loading: _checkingIn == t.id,
                onCheckIn: _checkingIn == null ? () => _checkIn(t) : null,
              ),
              12.verticalSpace,
            ],
          ],
          if (upcoming.isNotEmpty) ...[
            16.verticalSpace,
            _SectionLabel(c: c, text: 'checkin_upcoming'.tr()),
            10.verticalSpace,
            for (final t in upcoming) ...[
              _TicketCard(c: c, ticket: t, loading: false, onCheckIn: null),
              12.verticalSpace,
            ],
          ],
        ],
      ),
    );
  }
}

/// "19 Dek" from a `YYYY-MM-DD` ticket date.
String _shortDate(String ymd) {
  final d = DateTime.tryParse(ymd);
  if (d == null) return ymd;
  return '${d.day} ${'month_short_${d.month}'.tr()}';
}

/// A rounded tile: the network image, or a brand tile with [fallback] on it.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.url, required this.size, required this.fallback});

  final String? url;
  final double size;
  final SvgGenImage fallback;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(gradient: AppGradients.brand),
      child: fallback.svg(
        width: size * 0.42,
        height: size * 0.42,
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: url == null
          ? tile
          : CachedNetworkImage(
              imageUrl: url!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              placeholder: (_, __) => tile,
              errorWidget: (_, __, ___) => tile,
            ),
    );
  }
}

class _BranchHeader extends StatelessWidget {
  const _BranchHeader({required this.c, required this.branch});

  final AppColorScheme c;
  final CheckinBranch branch;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Thumb(
          url: sanitizeImageUrl(branch.image ?? branch.partnerLogo),
          size: 52.w,
          fallback: Assets.icons.location,
        ),
        12.horizontalSpace,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                branch.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.semibold18.copyWith(color: c.textPrimary),
              ),
              if (branch.address != null) ...[
                2.verticalSpace,
                Text(
                  branch.address!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.regular13.copyWith(color: c.textSecondary),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.c,
    required this.ticket,
    required this.loading,
    required this.onCheckIn,
  });

  final AppColorScheme c;
  final CheckinTicket ticket;
  final bool loading;
  final VoidCallback? onCheckIn;

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final title = [
      t.activityName,
      if (t.subcourseName != null) t.subcourseName!,
    ].where((s) => s.isNotEmpty).join(' · ');
    final when = [
      _shortDate(t.ticketDate),
      if (t.timeRange != null) t.timeRange!,
    ].join(' · ');
    final footer = _footer(t);

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Assets.icons.logoTransparent.image(
                  width: 64.w,
                  height: 26.h,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                ),
                12.verticalSpace,
                Text(
                  'ticket_number'.tr(args: [t.ticketNo]),
                  style: AppText.semibold18
                      .copyWith(fontSize: 24.sp, color: c.textPrimary),
                ),
                if (title.isNotEmpty) ...[
                  4.verticalSpace,
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.semibold14.copyWith(color: c.textPrimary),
                  ),
                ],
                4.verticalSpace,
                Text(
                  when,
                  style: AppText.regular14.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (footer != null) ...[
            _TearLine(color: c.border),
            Padding(padding: EdgeInsets.all(16.w), child: footer),
          ],
        ],
      ),
    );
  }

  /// The one thing to do or know about this ticket, or nothing.
  Widget? _footer(CheckinTicket t) {
    switch (t.attendance) {
      case CheckinAttendance.attended:
        return _StatusRow(
          color: AppColors.green,
          text: 'checkin_done'.tr(),
          trailing: t.attendedAt != null
              ? DateFormat('HH:mm').format(t.attendedAt!)
              : null,
        );
      case CheckinAttendance.notAttended:
        return _StatusRow(
            color: AppColors.error, text: 'checkin_marked_missed'.tr());
      case CheckinAttendance.none:
      case CheckinAttendance.unknown:
        if (!t.canCheckIn) return null;
        return CommonButton.elevated(
          text: 'checkin_im_here'.tr(),
          loading: loading,
          enabled: onCheckIn != null,
          onPressed: onCheckIn,
        );
    }
  }
}

/// A tinted full-width row standing where the button was: the outcome.
class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.color, required this.text, this.trailing});

  final Color color;
  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Assets.icons.notification.tick.svg(
            width: 20.w,
            height: 20.w,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          ),
          10.horizontalSpace,
          Expanded(
            child: Text(text,
                style: AppText.semibold14.copyWith(color: color)),
          ),
          if (trailing != null)
            Text(trailing!, style: AppText.semibold14.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.c, required this.text});

  final AppColorScheme c;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppText.semibold16.copyWith(color: c.textPrimary));
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.c, required this.text, this.inline = false});

  final AppColorScheme c;
  final String text;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppText.regular14.copyWith(color: c.textSecondary),
      ),
    );
    if (inline) return child;
    return Center(
      child: Padding(padding: EdgeInsets.all(24.w), child: child),
    );
  }
}

/// The dashed line a paper ticket tears along, between its stub and its body.
class _TearLine extends StatelessWidget {
  const _TearLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: CustomPaint(
        size: Size(double.infinity, 1.h),
        painter: _DashPainter(color),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const dash = 6.0, gap = 4.0;
    for (double x = 0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, 0), Offset(x + dash, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
