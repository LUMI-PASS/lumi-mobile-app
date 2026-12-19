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
          20.verticalSpace,
          _SectionLabel(c: c, text: 'checkin_today'.tr()),
          8.verticalSpace,
          if (todays.isEmpty)
            _Message(
              c: c,
              text: data.tickets.isEmpty
                  ? 'checkin_no_tickets'.tr()
                  : 'checkin_no_tickets_today'.tr(),
              inline: true,
            )
          else ...[
            for (final t in todays) ...[
              _TicketCard(
                c: c,
                ticket: t,
                loading: _checkingIn == t.id,
                onCheckIn: _checkingIn == null ? () => _checkIn(t) : null,
              ),
              12.verticalSpace,
            ],
            Text(
              'checkin_show_staff'.tr(),
              textAlign: TextAlign.center,
              style: AppText.regular14.copyWith(color: c.textSecondary),
            ),
          ],
          if (upcoming.isNotEmpty) ...[
            24.verticalSpace,
            _SectionLabel(c: c, text: 'checkin_upcoming'.tr()),
            4.verticalSpace,
            Text(
              'checkin_not_today_hint'.tr(),
              style: AppText.regular12.copyWith(color: c.textMuted),
            ),
            8.verticalSpace,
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

class _BranchHeader extends StatelessWidget {
  const _BranchHeader({required this.c, required this.branch});

  final AppColorScheme c;
  final CheckinBranch branch;

  @override
  Widget build(BuildContext context) {
    final image = sanitizeImageUrl(branch.partnerLogo ?? branch.image);
    final subtitle = [
      if (branch.partnerTitle != null && branch.partnerTitle != branch.title)
        branch.partnerTitle!,
      if (branch.address != null) branch.address!,
    ].join(' · ');
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: SizedBox(
              width: 56.w,
              height: 56.w,
              child: image != null
                  ? CachedNetworkImage(
                      imageUrl: image,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => ColoredBox(color: c.control),
                      errorWidget: (_, __, ___) => ColoredBox(color: c.control),
                    )
                  : ColoredBox(color: c.control),
            ),
          ),
          12.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  branch.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.semibold18.copyWith(color: c.textPrimary),
                ),
                if (subtitle.isNotEmpty) ...[
                  4.verticalSpace,
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.regular12.copyWith(color: c.textSecondary),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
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

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: ColoredBox(
        color: c.surface,
        child: Stack(
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration:
                    BoxDecoration(gradient: AppGradients.ticketStubGlow),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Assets.icons.logoTransparent.image(
                        width: 80.w,
                        height: 32.h,
                        fit: BoxFit.cover,
                      ),
                      const Spacer(),
                      _attendanceChip(t.attendance),
                    ],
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
                      style: AppText.semibold14.copyWith(color: c.textPrimary),
                    ),
                  ],
                  6.verticalSpace,
                  Text(
                    [
                      '${'ticket_date_label'.tr()} ${t.ticketDate}',
                      if (t.timeRange != null)
                        '${'ticket_time_label'.tr()} ${t.timeRange}',
                    ].join('   '),
                    style: AppText.regular14.copyWith(color: c.textSecondary),
                  ),
                  if (t.attendance == CheckinAttendance.attended &&
                      t.attendedAt != null) ...[
                    6.verticalSpace,
                    Text(
                      'checkin_done_at'.tr(
                          args: [DateFormat('HH:mm').format(t.attendedAt!)]),
                      style: AppText.regular12.copyWith(color: AppColors.green),
                    ),
                  ],
                  if (t.canCheckIn &&
                      t.attendance == CheckinAttendance.none) ...[
                    16.verticalSpace,
                    CommonButton.elevated(
                      text: 'checkin_im_here'.tr(),
                      loading: loading,
                      enabled: onCheckIn != null,
                      onPressed: onCheckIn,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The mark on a ticket, or nothing while it is unmarked.
Widget _attendanceChip(CheckinAttendance attendance) {
  switch (attendance) {
    case CheckinAttendance.attended:
      return _Chip(color: AppColors.green, text: 'checkin_done'.tr());
    case CheckinAttendance.notAttended:
      return _Chip(color: AppColors.error, text: 'checkin_marked_missed'.tr());
    case CheckinAttendance.none:
    case CheckinAttendance.unknown:
      return const SizedBox.shrink();
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(40.r),
      ),
      child: Text(text, style: AppText.semibold12.copyWith(color: color)),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.c, required this.text});

  final AppColorScheme c;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: AppText.semibold18.copyWith(color: c.textSection));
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
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16.r),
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
