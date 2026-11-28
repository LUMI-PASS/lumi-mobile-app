import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/extensions/sizedbox_extensions.dart';
import 'package:lumi_pass/common/extensions/theme_extensions.dart';
import 'package:lumi_pass/common/router/app_router.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/utils/image_url.dart';
import 'package:lumi_pass/common/widget/base_app_bar.dart';
import 'package:lumi_pass/common/widget/frosted_card.dart';
import 'package:lumi_pass/data/api_model/family_event.dart';
import 'package:lumi_pass/data/service/family_event_service.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:lumi_pass/presentation/app/home/family_event/family_event_page.dart';

/// Every published children's event, as a feed: the home shelf's "view all".
///
/// Read like a news list — one card per event, poster on top, soonest first
/// (the server's order). Opens with what the shelf already [preloaded] so the
/// tap does not land on a spinner, then refreshes; pull down to refresh again.
@RoutePage()
class FamilyEventsPage extends StatefulWidget {
  const FamilyEventsPage({super.key, this.preloaded});

  final List<FamilyEvent>? preloaded;

  @override
  State<FamilyEventsPage> createState() => _FamilyEventsPageState();
}

class _FamilyEventsPageState extends State<FamilyEventsPage> {
  late List<FamilyEvent>? _events = widget.preloaded;
  bool _failed = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final events =
          await fetchFamilyEvents(getIt<Dio>(), context.locale.languageCode);
      if (!mounted) return;
      setState(() {
        _events = events;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      // A failed refresh over a list already on screen keeps the list.
      setState(() => _failed = _events == null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = DateTime.now();
    final events = _events?.where((e) => e.expiresAt.isAfter(now)).toList();

    return Scaffold(
      backgroundColor: c.scaffoldBg,
      appBar: BaseAppBar(title: 'family_events_title'.tr()),
      body: events == null
          ? (_failed
              ? _message(context, 'shop_error_title'.tr(), retry: true)
              : const Center(child: CircularProgressIndicator()))
          : RefreshIndicator(
              onRefresh: _load,
              child: events.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 200.h),
                        _message(context, 'family_events_empty'.tr()),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                      itemCount: events.length,
                      separatorBuilder: (_, __) => 12.kh,
                      itemBuilder: (context, i) => _EventCard(
                        event: events[i],
                        onTap: () => context.router.push(
                          FamilyEventRoute(events: events, initialIndex: i),
                        ),
                      ),
                    ),
            ),
    );
  }

  Widget _message(BuildContext context, String text, {bool retry = false}) {
    final c = context.colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppText.semibold16.copyWith(color: c.textPrimary),
          ),
          if (retry) ...[
            12.kh,
            TextButton(
              onPressed: () {
                setState(() => _failed = false);
                _load();
              },
              style: TextButton.styleFrom(foregroundColor: c.primary),
              child: Text('retry'.tr()),
            ),
          ],
        ],
      ),
    );
  }
}

/// One event in the feed: poster, title, when and where, and the opening of
/// the description — enough to decide whether to open it.
class _EventCard extends StatelessWidget {
  const _EventCard({required this.event, required this.onTap});

  final FamilyEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.locale.languageCode;
    final image = sanitizeImageUrl(event.imageUrl);
    final meta = [
      if (event.dates.isNotEmpty)
        formatFamilyEventDate(lang, event.dates.first),
      if (event.venue != null) event.venue!,
    ].join(' · ');

    return FrostedCard(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(16.r),
      clipBehavior: Clip.antiAlias,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ColoredBox(
              color: c.control,
              child: image == null
                  ? Center(
                      child: Icon(Icons.event_outlined, color: c.textSecondary))
                  : CachedNetworkImage(
                      imageUrl: image,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Center(
                        child:
                            Icon(Icons.event_outlined, color: c.textSecondary),
                      ),
                    ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(12.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.semibold16.copyWith(color: c.textPrimary),
                ),
                if (meta.isNotEmpty) ...[
                  4.kh,
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.medium13.copyWith(color: c.primary),
                  ),
                ],
                if (event.summary.trim().isNotEmpty) ...[
                  6.kh,
                  Text(
                    event.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.regular14.copyWith(
                      color: c.textSecondary,
                      height: 1.4,
                    ),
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
