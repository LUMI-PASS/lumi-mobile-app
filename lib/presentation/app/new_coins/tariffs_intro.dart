import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:lumi_pass/data/storage/storage.dart';
import 'package:lumi_pass/di/injection.dart';
import 'package:lumi_pass/domain/repo/new_coins/new_coins_repository.dart';
import 'package:lumi_pass/presentation/app/new_coins/new_coins_page.dart';

/// One at a time: the owed flag is only cleared once the push goes through, so
/// a bump that lands while the shelf is being fetched must not fetch it twice.
bool _showing = false;

/// Shows the tariffs if they are owed: the Lumi Coin shelf, full screen, with
/// a ✕ to close it.
///
/// Owed means the user has explored a detail page AND searched or filtered —
/// see [TariffsIntroTrigger], which owns those two conditions. NOT shown on
/// sign-in: signing in says nothing about wanting a coin pack, and the screen
/// was the first thing a new account saw before anything else had happened.
///
/// Called by MainPage, both on launch (an app closed on the debt comes back to
/// it) and the moment the debt is incurred (`tariffsIntroDue`).
///
/// The shelf is fetched BEFORE anything is pushed: with nothing on sale (or no
/// connection) the user is left where they are rather than put on a screen
/// that would only close itself — and the debt stands, so the next launch
/// tries again instead of the one showing being spent on nothing.
///
/// Returns whether the intro was shown, so the caller does not stack another
/// interstitial on the same launch.
Future<bool> showTariffsIntroIfDue(BuildContext context) async {
  final storage = getIt<Storage>();
  if (_showing) return false;
  if (storage.tariffsIntroShown() == true) return false;
  if (storage.tariffsIntroOwed.call() != true) return false;

  _showing = true;
  try {
    try {
      final catalogue = await getIt<NewCoinsRepository>().getCatalogue();
      if (!catalogue.isOnSale) return false;
    } catch (_) {
      return false;
    }
    if (!context.mounted) return false;
    // Held across the two writes below rather than reading `context.router`
    // after them — the root router is the same object either way.
    final router = context.router.root;

    // Spent BEFORE the push, so an app killed on the screen does not bring it
    // back, and the two halves stop being recorded from here on.
    await storage.tariffsIntroShown.set(true);
    await storage.tariffsIntroOwed.set(null);

    // Over the tabs and the bottom nav, sliding up like a sheet — a
    // fullscreen dialog route is the platform's own "modal you close with ✕".
    //
    // Through the ROOT AutoRouter, like the interests question — not
    // `Navigator.of(context, rootNavigator: true)`, whose navigator sits
    // outside every AutoRouter scope: there `context.router` throws, and the
    // shelf and the checkout/FAQ screens it opens (BaseAppBar) all call it.
    await router.pushWidget<bool>(
      const NewCoinsPage(isIntro: true),
      fullscreenDialog: true,
    );
    return true;
  } finally {
    _showing = false;
  }
}
