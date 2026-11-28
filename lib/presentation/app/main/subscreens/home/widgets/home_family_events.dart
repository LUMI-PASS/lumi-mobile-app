import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/utils/image_url.dart';
import 'package:lumi_pass/data/api_model/family_event.dart';
import 'package:lumi_pass/data/service/family_event_service.dart';
import 'package:lumi_pass/common/router/app_router.dart';
import 'package:lumi_pass/di/injection.dart';

import 'home_common.dart';

/// Tiles on home; the rest are one tap away on the events page.
const _shelfSize = 6;

class HomeFamilyEvents extends StatefulWidget {
  const HomeFamilyEvents({super.key, required this.refreshKey});

  final Object? refreshKey;

  @override
  State<HomeFamilyEvents> createState() => _HomeFamilyEventsState();
}

class _HomeFamilyEventsState extends State<HomeFamilyEvents> {
  String? _language;
  Future<List<FamilyEvent>>? _events;
  Timer? _expiryTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = context.locale.languageCode;
    if (_language != language) {
      _language = language;
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant HomeFamilyEvents oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshKey != oldWidget.refreshKey) _load();
  }

  void _load() {
    _expiryTimer?.cancel();
    final request = fetchFamilyEvents(getIt<Dio>(), _language!);
    _events = request;
    unawaited(request.then<void>((events) {
      if (!mounted || _events != request) return;
      final now = DateTime.now();
      DateTime? nextExpiry;
      for (final event in events) {
        if (event.expiresAt.isAfter(now) &&
            (nextExpiry == null || event.expiresAt.isBefore(nextExpiry))) {
          nextExpiry = event.expiresAt;
        }
      }
      if (nextExpiry != null) {
        _expiryTimer = Timer(nextExpiry.difference(now), () {
          if (mounted) setState(_load);
        });
      }
    }, onError: (Object _) {
      // This optional shelf stays hidden on older servers and on network errors.
    }));
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<FamilyEvent>>(
      future: _events,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            snapshot.hasError) {
          return const SizedBox.shrink();
        }
        final now = DateTime.now();
        final events = (snapshot.data ?? const <FamilyEvent>[])
            .where((event) => event.expiresAt.isAfter(now))
            .toList();
        if (events.isEmpty) return const SizedBox.shrink();
        final shelf = events.take(_shelfSize).toList();

        // Upcoming events: poster tiles with the date on them, set after the
        // activity rows so they read as what is on, not as things to book.
        return Padding(
          padding: EdgeInsets.only(top: 20.h, bottom: 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(
                title: 'family_events_title'.tr(),
                onViewAll: () =>
                    context.router.push(FamilyEventsRoute(preloaded: events)),
              ),
              SizedBox(height: 12.h),
              SizedBox(
                // Poster + gap + two title lines + the venue line, measured
                // at the phone's own text size: a fixed height overflowed as
                // soon as a title took both lines.
                height: _tileHeight(context),
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  scrollDirection: Axis.horizontal,
                  itemCount: shelf.length,
                  separatorBuilder: (_, __) => SizedBox(width: 12.w),
                  itemBuilder: (context, i) => _PosterTile(
                    event: shelf[i],
                    onTap: () => context.router.push(
                      FamilyEventRoute(events: events, initialIndex: i),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

double _tileHeight(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context);
  final title = scale.scale(14.sp) * 1.25 * 2;
  final venue = scale.scale(12.sp) * 1.4;
  return 176.h + 8.h + title + 2.h + venue + 6.h;
}

/// One upcoming event: a portrait poster with its date on it, then the title
/// and where it is.
class _PosterTile extends StatelessWidget {
  const _PosterTile({required this.event, required this.onTap});

  final FamilyEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.locale.languageCode;
    final first = event.dates.isEmpty ? null : event.dates.first.date;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 132.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SizedBox(
                width: 132.w,
                height: 176.h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _Poster(event: event),
                    if (first != null)
                      Positioned(
                        top: 8.h,
                        left: 8.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 8.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '${first.day}',
                                style: AppText.bold16.copyWith(
                                  color: AppColors.ink,
                                  height: 1.05,
                                ),
                              ),
                              Text(
                                DateFormat('MMM', lang)
                                    .format(first)
                                    .replaceAll('.', '')
                                    .toUpperCase(),
                                style: AppText.bold10.copyWith(
                                  color: AppColors.brandPurple,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              event.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.semibold14.copyWith(
                color: c.textPrimary,
                height: 1.25,
              ),
            ),
            if (event.venue != null) ...[
              SizedBox(height: 2.h),
              Text(
                event.venue!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.regular12
                    .copyWith(color: c.textSecondary, height: 1.4),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.event});

  final FamilyEvent event;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.control,
      child: CachedNetworkImage(
        imageUrl: sanitizeImageUrl(event.imageUrl)!,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => const Center(
          child: Icon(Icons.event_outlined),
        ),
      ),
    );
  }
}
