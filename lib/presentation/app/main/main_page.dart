import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lumi_pass/common/router/app_router.dart';
import 'package:lumi_pass/common/utils/home_scroll_to_top.dart';
import 'package:lumi_pass/data/service/deeplink_service.dart';
import 'package:lumi_pass/data/service/tariffs_intro_trigger.dart';
import 'package:lumi_pass/data/storage/storage.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:lumi_pass/presentation/auth/interests/parent_interests_page.dart';
import 'package:lumi_pass/presentation/app/main/widgets/custom_bottomnavigation.dart';
import 'package:lumi_pass/presentation/app/main/widgets/onboarding_bottomsheet.dart';
import 'package:lumi_pass/presentation/app/main/widgets/packet_ad_screen.dart';
import 'package:lumi_pass/presentation/app/main/widgets/profile_prompt_banner.dart';
import 'package:lumi_pass/presentation/app/new_coins/tariffs_intro.dart';

/// Index of the Profile tab in [MainPage]'s bottom nav. Keep in sync with the
/// `routes` list in [_MainPageState.build] and `_tabs` in [CustomBottomBar].
const int profileTabIndex = 4;

/// Index of the search tab — what an empty bookings list sends the parent to.
const int searchTabIndex = 1;

/// Switches the bottom nav to the Profile tab. Callable from anywhere inside a
/// tab (e.g. the Home header), since it walks up to [MainPage]'s tabs router.
void openProfileTab(BuildContext context) =>
    AutoTabsRouter.of(context).setActiveIndex(profileTabIndex);

@RoutePage()
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final _storage = getIt<Storage>();

  late bool _showPrompt = _promptIsDue();

  @override
  void initState() {
    super.initState();
    // The tabs exist now, so a deep link finally has a home screen to land on
    // top of. Anything held during the cold start (see DeeplinkService) is
    // replayed here — this is the one chokepoint every route into the app
    // passes through, whether the user came via onboarding, login, or straight
    // in with a token.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getIt<DeeplinkService>().markAppReady();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // A new account that closed the app on "what are you looking for?" is
      // asked again before anything else is put on screen.
      await askInterestsIfOwed(context.router.root);
      if (!mounted) return;
      // A new account's first launch is over once it gets here; nothing
      // reads `needsOnboarding` after this point.
      if (_storage.needsOnboarding.call() == true) {
        await _storage.needsOnboarding.set(false);
      }
      // The tariffs, if the user earned them on an earlier run and the app was
      // closed before they went up (see TariffsIntroTrigger) — and then not
      // the packet ad on top of them in the same launch.
      if (!mounted) return;
      if (await showTariffsIntroIfDue(context)) return;
      if (!mounted) return;
      await _showPacketAdIfDue();
    });

    // ...and the moment they fall due mid-session, which is the normal case:
    // the second of the two moments is a search or a detail page closed, both
    // of which happen long after this launch began.
    tariffsIntroDue.addListener(_onTariffsIntroDue);
  }

  @override
  void dispose() {
    tariffsIntroDue.removeListener(_onTariffsIntroDue);
    super.dispose();
  }

  void _onTariffsIntroDue() => unawaited(_showTariffsIntroSoon());

  /// Lets the screen the user just acted on settle — the results they searched
  /// for, or the list a detail page popped back to — before covering it.
  Future<void> _showTariffsIntroSoon() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    await showTariffsIntroIfDue(context);
  }

  /// The full-screen packet ad, gated on Remote Config, `is_ad_seen`, and a
  /// packet actually being on sale — see [maybeShowPacketAd], which owns every
  /// one of those conditions and the settle delay. Returns whether it was shown.
  ///
  /// Here rather than on the home tab because it is an interstitial: it belongs
  /// to the launch, not to a screen, and MainPage is the one chokepoint every
  /// route into the app passes through.
  Future<bool> _showPacketAdIfDue() => maybeShowPacketAd(
        context,
        onBuy: () => context.router.push(AksiyaRoute()),
      );

  /// Ask only while there is something to ask for: the prompt is gone once the
  /// user has closed it, and once they have actually given us a name.
  bool _promptIsDue() =>
      _storage.profilePromptDismissed.call() != true &&
      (_storage.parentName.call() ?? '').isEmpty;

  void _dismissPrompt() {
    _storage.profilePromptDismissed.set(true);
    setState(() => _showPrompt = false);
  }

  /// The banner's own CTA — the same name + child form that used to be forced
  /// on first launch, now opened on purpose.
  Future<void> _openProfileForm() async {
    await showOnboardingBottomsheet(context);
    if (!mounted) return;
    // Filling it in retires the banner; backing out leaves it up.
    setState(() => _showPrompt = _promptIsDue());
  }

  @override
  Widget build(context) {
    // Subscribe to locale changes so the bottom nav labels update immediately.
    context.locale;

    // Order — Home · Search · Bookings · Tariffs · Profile. Search is second
    // because it is the other way into the same catalog the home feed lists,
    // so it belongs next to it. It took the map's place: the map is the first
    // thing on that screen rather than a tab of its own. `Muassasalar` (the
    // centres tab, `SearchPage`) is off the bar for now — the section is still
    // a coming-soon card, and the centres it would have shown are on the map.
    //
    // The third slot is the booking list (`Bronlar`, `MyBookingsRoute` — the
    // same screen Profile's "Bronlarim" tile opens), in the place the Shorts
    // feed held. Shorts is off the bar for now; Home's "view as reels" pushes
    // `ShortsRoute` instead. Putting it back is a change here, in `_tabs`, in
    // the router's `MainRoute` children and in `DeepLinkRoutes._tab*`.
    //
    // The fourth slot is the Lumi Coin shelf (`Тарифы`). `CalendarRoute`, the
    // older booking tab, stays out of the router.
    final routes = <PageRouteInfo>[
      const HomeRoute(),
      const SearchCategoriesRoute(),
      const MyBookingsRoute(),
      NewCoinsRoute(),
      ProfileRoute(),
    ];

    return AutoTabsScaffold(
      extendBody: true,
      routes: routes,
      // The banner is built here, not inside a tab, so it rides above the nav on
      // every tab and survives switching between them.
      bottomNavigationBuilder: (context, tabsRouter) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_showPrompt)
              ProfilePromptBanner(
                onTap: _openProfileForm,
                onDismiss: _dismissPrompt,
              ),
            CustomBottomBar(
              selectedIndex: tabsRouter.activeIndex,
              onItemSelected: (index) {
                // Home again while on Home: back to the top of the feed.
                if (index == 0 && tabsRouter.activeIndex == 0) {
                  homeScrollToTop.value++;
                }
                tabsRouter.setActiveIndex(index);
              },
            ),
          ],
        );
      },
    );
  }
}
