import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/utils/image_url.dart';
import 'package:lumi_pass/common/widget/frosted_card.dart';
import 'package:lumi_pass/data/api_model/family_event.dart';
import 'package:lumi_pass/data/service/family_event_service.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:url_launcher/url_launcher.dart';

import 'home_common.dart';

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

        return Padding(
          padding: EdgeInsets.only(top: 16.h, bottom: 12.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeSectionHeader(title: 'family_events_title'.tr()),
              SizedBox(height: 10.h),
              SizedBox(
                height: 200.h,
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  scrollDirection: Axis.horizontal,
                  itemCount: events.length,
                  separatorBuilder: (_, __) => SizedBox(width: 10.w),
                  itemBuilder: (context, index) {
                    final event = events[index];
                    return FrostedCard(
                      width: 186.w,
                      padding: EdgeInsets.zero,
                      borderRadius: BorderRadius.circular(16.r),
                      clipBehavior: Clip.antiAlias,
                      onTap: () => _showEvent(context, event),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 110.h,
                            width: double.infinity,
                            child: _Poster(event: event),
                          ),
                          Padding(
                            padding: EdgeInsets.all(10.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.semibold14.copyWith(
                                    color: context.colors.textPrimary,
                                  ),
                                ),
                                if (event.dates.isNotEmpty)
                                  Text(
                                    _formatDate(context, event.dates.first),
                                    maxLines: 1,
                                    style: AppText.medium13.copyWith(
                                      color: context.colors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

String _formatDate(
    BuildContext context, ({DateTime date, String? time}) entry) {
  final date = DateFormat.MMMd(context.locale.languageCode).format(entry.date);
  return entry.time == null ? date : '$date · ${entry.time}';
}

Future<void> _showEvent(BuildContext context, FamilyEvent event) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) {
      final age = switch ((event.ageMin, event.ageMax)) {
        (final int min, final int max) => min == max ? '$min' : '$min–$max',
        (final int min, null) => '$min+',
        (null, final int max) => '≤ $max',
        _ => null,
      };
      final price = event.isFree
          ? 'family_events_free'.tr()
          : event.priceMin == null
              ? null
              : 'family_events_price_from'.tr(args: [
                  NumberFormat.decimalPattern(context.locale.languageCode)
                      .format(event.priceMin),
                ]);
      final details = [
        ...event.dates.map((date) => _formatDate(context, date)),
        if (event.venue != null) event.venue!,
        if (event.address != null && event.address != event.venue)
          event.address!,
        if (age != null) '${'age'.tr()}: $age',
        if (price != null) price,
      ];
      final phone = event.bookingPhone;
      final booking = event.bookingUrl ??
          (phone == null ? null : Uri(scheme: 'tel', path: phone));
      final source = event.sourceUrl;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: AspectRatio(
                  aspectRatio: 16 / 10,
                  child: _Poster(event: event, fit: BoxFit.contain),
                ),
              ),
              SizedBox(height: 12.h),
              Text(event.title, style: AppText.bold18),
              SizedBox(height: 8.h),
              Text(event.summary),
              if (details.isNotEmpty) ...[
                SizedBox(height: 12.h),
                ...details.map((line) => Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Text(line),
                    )),
              ],
              if (booking != null)
                FilledButton(
                  onPressed: () => _openEventLink(context, booking),
                  child: Text('family_events_booking'.tr()),
                ),
              if (source != null && source != booking)
                TextButton(
                  onPressed: () => _openEventLink(context, source),
                  child: Text('family_events_source'.tr()),
                ),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> _openEventLink(BuildContext context, Uri uri) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Use the same feedback when the OS declines or cannot open the link.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('family_events_link_error'.tr())),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.event, this.fit = BoxFit.cover});

  final FamilyEvent event;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.control,
      child: CachedNetworkImage(
        imageUrl: sanitizeImageUrl(event.imageUrl)!,
        fit: fit,
        errorWidget: (_, __, ___) => const Center(
          child: Icon(Icons.event_outlined),
        ),
      ),
    );
  }
}
