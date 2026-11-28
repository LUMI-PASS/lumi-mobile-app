import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_gradients.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/utils/image_url.dart';
import 'package:lumi_pass/common/widget/auth/gradient_button.dart';
import 'package:lumi_pass/common/widget/detail/detail_card.dart';
import 'package:lumi_pass/common/widget/frosted_card.dart';
import 'package:lumi_pass/common/widget/stretchy_hero.dart';
import 'package:lumi_pass/data/api_model/family_event.dart';
import 'package:lumi_pass/common/router/app_router.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/home/widgets/home_common.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/home/widgets/home_icons.dart';
import 'package:url_launcher/url_launcher.dart';

const double _kHeroHeight = 360;

/// The upcoming events, one page each, opened at [initialIndex].
///
/// A pushed page, not a bottom sheet — every other piece of information in the
/// app opens as a page. Built like the other detail screens (stretchy hero,
/// [DetailCard] sections, frosted back control, the one action pinned at the
/// bottom).
///
/// Events are read like news, so the page does not end in a dead end: it
/// closes with "Boshqa tadbirlar", up to three of the other [events]. Opening
/// one switches events INSIDE this page — the new one slides up from the top
/// of its own fresh scroll view — so Back still returns to where the reader
/// came from rather than walking back through every event they looked at.
///
/// Not `router.replace` with this same route: auto_route keeps the page (same
/// route, same key) and only swaps its arguments, so the content changed in
/// place with no transition and the scroll stayed at the bottom.
///
/// There is no sideways swipe: it fought the iOS back gesture and made whole
/// detail screens slide past like a slideshow.
///
/// No fetch: the caller already holds the published records, and there is no
/// single-event endpoint.
@RoutePage()
class FamilyEventPage extends StatefulWidget {
  const FamilyEventPage({
    super.key,
    required this.events,
    this.initialIndex = 0,
  });

  final List<FamilyEvent> events;
  final int initialIndex;

  @override
  State<FamilyEventPage> createState() => _FamilyEventPageState();
}

class _FamilyEventPageState extends State<FamilyEventPage> {
  late int _index = widget.initialIndex;

  /// The events after this one first, then from the start: "what else is on",
  /// leading with what comes next.
  List<int> get _others {
    final n = widget.events.length;
    return [
      for (var k = 1; k < n; k++) (_index + k) % n,
    ].take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final safeTop = MediaQuery.of(context).viewPadding.top;
    final safeBottom = MediaQuery.of(context).viewPadding.bottom;
    final events = widget.events;
    final current = events[_index];
    final booking = _bookingUri(current);

    return Scaffold(
      backgroundColor: c.scaffoldBg,
      body: Stack(
        children: [
          // A new key per event: a fresh [_EventView] (so a fresh scroll
          // position, at the top) slides up and fades in over the old one.
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 380),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (current, previous) => Stack(
              fit: StackFit.expand,
              children: [...previous, if (current != null) current],
            ),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.12),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _EventView(
              key: ValueKey(_index),
              event: current,
              others: [for (final i in _others) (index: i, event: events[i])],
              onOpen: (i) => setState(() => _index = i),
              onSeeAll: () =>
                  context.router.replace(FamilyEventsRoute(preloaded: events)),
              bottomRoom: safeBottom + 24.h + (booking != null ? 72.h : 0),
            ),
          ),
          Positioned(
            top: safeTop + 8.h,
            left: 16.w,
            child: DetailControlButton(
              onTap: () => context.router.maybePop(),
              child: HomeIcon(Assets.icons.home.arrow,
                  size: 16, color: c.textPrimary),
            ),
          ),
          if (booking != null)
            Positioned(
              left: 16.w,
              right: 16.w,
              bottom: safeBottom + 12.h,
              child: GradientButton(
                text: 'family_events_booking'.tr(),
                onPressed: () => _openEventLink(context, booking),
              ),
            ),
        ],
      ),
    );
  }
}

Uri? _bookingUri(FamilyEvent e) {
  final phone = e.bookingPhone;
  return e.bookingUrl ??
      (phone == null
          ? null
          : Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[^\d+]'), '')));
}

/// One event, scrolled on its own.
class _EventView extends StatefulWidget {
  const _EventView({
    super.key,
    required this.event,
    required this.others,
    required this.onOpen,
    required this.onSeeAll,
    required this.bottomRoom,
  });

  final FamilyEvent event;
  final List<({int index, FamilyEvent event})> others;
  final ValueChanged<int> onOpen;
  final VoidCallback onSeeAll;
  final double bottomRoom;

  @override
  State<_EventView> createState() => _EventViewState();
}

class _EventViewState extends State<_EventView> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final e = widget.event;
    final lang = context.locale.languageCode;
    final age = _age(e);
    final price = _price(e, lang);

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        SliverToBoxAdapter(
          child: StretchyHero(
            controller: _scroll,
            height: _kHeroHeight.h,
            child: _PosterHero(event: e),
          ),
        ),
        SliverToBoxAdapter(
          child: Column(
            children: [
              DetailCard(
                c: c,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.title,
                      style: AppText.bold18.copyWith(
                          color: c.textPrimary, fontSize: 22.sp, height: 1.2),
                    ),
                    if (e.dates.isNotEmpty ||
                        age != null ||
                        price != null ||
                        e.languages.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          if (e.dates.isNotEmpty)
                            _Pill(
                              text: formatFamilyEventDate(lang, e.dates.first),
                              strong: true,
                            ),
                          if (age != null) _Pill(text: age),
                          if (price != null) _Pill(text: price),
                          if (e.languages.isNotEmpty)
                            _Pill(
                              text: 'family_events_language'.tr(args: [
                                e.languages
                                    .map(
                                        (l) => 'family_events_language_$l'.tr())
                                    .join(', '),
                              ]),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (e.dates.length > 1) ...[
                SizedBox(height: 12.h),
                DetailCard(
                  c: c,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DetailCardHeader(
                        c: c,
                        icon: Assets.icons.detail.icCalendar,
                        iconGradient: AppGradients.brand,
                        title: 'family_events_when'.tr(),
                      ),
                      SizedBox(height: 10.h),
                      for (final d in e.dates)
                        Padding(
                          padding: EdgeInsets.only(bottom: 6.h),
                          child: Text(
                            formatFamilyEventDate(lang, d),
                            style:
                                AppText.medium14.copyWith(color: c.textPrimary),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (e.venue != null ||
                  e.address != null ||
                  e.bookingPhone != null) ...[
                SizedBox(height: 12.h),
                DetailCard(
                  c: c,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DetailCardHeader(
                        c: c,
                        icon: Assets.icons.detail.icLocation,
                        iconGradient: AppGradients.indigo,
                        title: 'family_events_venue'.tr(),
                      ),
                      SizedBox(height: 10.h),
                      if (e.venue != null)
                        Text(
                          e.venue!,
                          style:
                              AppText.semibold14.copyWith(color: c.textPrimary),
                        ),
                      if (e.address != null && e.address != e.venue) ...[
                        SizedBox(height: 4.h),
                        Text(
                          e.address!,
                          style: AppText.regular14
                              .copyWith(color: c.textSecondary),
                        ),
                      ],
                      // The number itself, not only behind the booking
                      // button: parents want to see and save it. Same row as
                      // the venue phones on the class detail page.
                      if (e.bookingPhone != null) ...[
                        if (e.venue != null || e.address != null)
                          SizedBox(height: 10.h),
                        _PhoneRow(
                          phone: e.bookingPhone!,
                          onTap: () => _openEventLink(
                            context,
                            Uri(
                              scheme: 'tel',
                              path: e.bookingPhone!
                                  .replaceAll(RegExp(r'[^\d+]'), ''),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (e.summary.trim().isNotEmpty) ...[
                SizedBox(height: 12.h),
                DetailCard(
                  c: c,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DetailCardHeader(
                        c: c,
                        icon: Assets.icons.detail.iconsaxQuestionMark,
                        iconGradient: AppGradients.brand,
                        title: 'family_events_about'.tr(),
                      ),
                      SizedBox(height: 10.h),
                      Text(
                        e.summary,
                        style: AppText.regular14.copyWith(
                          color: c.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (widget.others.isNotEmpty) ...[
                SizedBox(height: 24.h),
                _OtherEvents(
                  others: widget.others,
                  onOpen: widget.onOpen,
                  onSeeAll: widget.onSeeAll,
                ),
              ],
              SizedBox(height: widget.bottomRoom),
            ],
          ),
        ),
      ],
    );
  }
}

/// The poster full-bleed, the way the class detail hero shows its photo,
/// with the same soft dark fade at the top so the back control stays legible.
/// Taller than the class hero: posters are portrait, so a 300pt band would
/// crop most of one away.
class _PosterHero extends StatelessWidget {
  const _PosterHero({required this.event});

  final FamilyEvent event;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final url = sanitizeImageUrl(event.imageUrl);
    final safeTop = MediaQuery.of(context).viewPadding.top;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (url == null)
          const DecoratedBox(
            decoration: BoxDecoration(gradient: AppGradients.indigo),
          )
        else
          CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            placeholder: (_, __) => ColoredBox(color: c.control),
            errorWidget: (_, __, ___) => ColoredBox(color: c.control),
          ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: safeTop + 72.h,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.28),
                    Colors.black.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Boshqa tadbirlar": what else is on, so a reader is never left at a dead
/// end. One frosted card of rows, like the headline lists elsewhere.
class _OtherEvents extends StatelessWidget {
  const _OtherEvents({
    required this.others,
    required this.onOpen,
    required this.onSeeAll,
  });

  final List<({int index, FamilyEvent event})> others;
  final ValueChanged<int> onOpen;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lang = context.locale.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: 'family_events_others'.tr(),
          onViewAll: onSeeAll,
        ),
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: FrostedCard(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            borderRadius: BorderRadius.circular(18.r),
            child: Column(
              children: [
                for (var k = 0; k < others.length; k++) ...[
                  if (k > 0) Divider(height: 1, indent: 72.w, color: c.divider),
                  InkWell(
                    onTap: () => onOpen(others[k].index),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 12.w, vertical: 10.h),
                      child: _OtherRow(event: others[k].event, lang: lang),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _OtherRow extends StatelessWidget {
  const _OtherRow({required this.event, required this.lang});

  final FamilyEvent event;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final url = sanitizeImageUrl(event.imageUrl);
    final meta = [
      if (event.dates.isNotEmpty)
        formatFamilyEventDate(lang, event.dates.first),
      if (event.venue != null) event.venue!,
    ].join(' · ');
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10.r),
          child: SizedBox(
            width: 48.w,
            height: 60.w,
            child: url == null
                ? ColoredBox(color: c.control)
                : CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => ColoredBox(color: c.control),
                  ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.semibold14.copyWith(color: c.textPrimary),
              ),
              if (meta.isNotEmpty) ...[
                SizedBox(height: 3.h),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.regular13.copyWith(color: c.textSecondary),
                ),
              ],
            ],
          ),
        ),
        Icon(Icons.chevron_right_rounded, color: c.textSecondary, size: 20),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.strong = false});

  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: strong ? c.primary.withValues(alpha: 0.14) : detailChipFill(c),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: AppText.medium13
            .copyWith(color: strong ? c.primary : c.textPrimary),
      ),
    );
  }
}

String? _age(FamilyEvent e) {
  final range = switch ((e.ageMin, e.ageMax)) {
    (final int min, final int max) => min == max ? '$min' : '$min–$max',
    (final int min, null) => '$min+',
    (null, final int max) => '≤ $max',
    _ => null,
  };
  return range == null ? null : '$range ${'family_events_years'.tr()}';
}

String? _price(FamilyEvent e, String lang) {
  if (e.isFree) return 'family_events_free'.tr();
  if (e.priceMin == null) return null;
  return 'family_events_price_from'
      .tr(args: [NumberFormat.decimalPattern(lang).format(e.priceMin)]);
}

/// "28-noy · 12:30" in the app's language. Shared with the home tiles and the
/// events list.
String formatFamilyEventDate(
    String languageCode, ({DateTime date, String? time}) entry) {
  final date = DateFormat.MMMd(languageCode).format(entry.date);
  return entry.time == null ? date : '$date · ${entry.time}';
}

/// A phone number as a tappable row — a port of `_VenuePhoneRow` on the class
/// detail page. Drawn as the organiser wrote it; only the `tel:` link strips it.
class _PhoneRow extends StatelessWidget {
  const _PhoneRow({required this.phone, required this.onTap});

  final String phone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: c.control,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(Icons.call_rounded, size: 18.w, color: AppColors.brandPurple),
            10.horizontalSpace,
            Expanded(
              child: Text(
                phone,
                style: AppText.medium14.copyWith(color: c.textPrimary),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20.w,
              color: c.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _openEventLink(BuildContext context, Uri uri) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Same feedback whether the OS declines the link or cannot open it.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('family_events_link_error'.tr())),
    );
  }
}
