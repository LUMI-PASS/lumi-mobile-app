import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:lumi_pass/common/base/base_storage.dart';
import 'package:lumi_pass/data/service/analytics_service.dart';
import 'package:lumi_pass/data/service/remote_config_service.dart';
import 'package:lumi_pass/data/storage/storage.dart';
import 'package:lumi_pass/di/injection.dart';

/// Asks for an App Store / Google Play rating with the stores' own prompt
/// (`SKStoreReviewController` on iOS, the Play In-App Review card on Android).
///
/// Store rules this is built around — do not "improve" past them:
///
/// * **No question first.** Google forbids asking anything ("Do you like the
///   app?") before or while the card is shown, and Apple forbids custom review
///   prompts (guideline 5.6.1). So there is no "Enjoying Lumi?" step that sends
///   only happy people on — the native prompt is shown or nothing is.
/// * **No reward.** Never tie coins, cashback or referral credit to a rating.
/// * **Never behind a button.** Both stores rate-limit the prompt (Apple: three
///   times a year) and say nothing about whether it appeared, so a button wired
///   to it would sometimes do nothing. The Profile row uses [openStoreListing].
///
/// It is asked for only after something went well ([maybeAsk] call sites: a
/// paid booking, a coin pack bought outside a booking, an activity rated 4–5★,
/// a search that found something, a third detail page explored), and only once
/// the install is a few days old, has been opened a few times, and was not
/// asked recently or on this version already. Every threshold is in Remote
/// Config, with `store_review_enabled` as the kill switch.
class StoreReviewService {
  StoreReviewService._();

  static final StoreReviewService instance = StoreReviewService._();

  /// The App Store id, needed by [openStoreListing] on iOS (Android uses the
  /// package name on its own).
  static const appStoreId = '6761327966';

  /// Pause between the happy moment and the prompt, so the success screen or
  /// the closing sheet has settled instead of being covered mid-animation.
  static const _settle = Duration(seconds: 2);

  /// Debug-only: `flutter run --dart-define=STORE_REVIEW=force` skips every
  /// gate except the kill switch, so the prompt can be seen on a device without
  /// waiting three days. On iOS a debug build always shows it; on Android the
  /// card only appears for a build installed from Play (internal test track).
  static const _override = String.fromEnvironment('STORE_REVIEW');
  static bool get _forced => kDebugMode && _override == 'force';

  final _review = InAppReview.instance;
  final _config = RemoteConfigService.instance;

  /// One prompt per app run at most, however many happy moments it has.
  bool _askedThisRun = false;

  Storage get _storage => getIt<Storage>();

  /// Counts this launch and stamps the first one. Call once per cold start.
  ///
  /// Device-level, like the other prompt bookkeeping: a sign-out does not make
  /// the person holding the phone a new reviewer.
  Future<void> recordLaunch() async {
    if (kIsWeb) return;
    try {
      final storage = _storage;
      if (storage.reviewFirstLaunchAt() == null) {
        await storage.reviewFirstLaunchAt.set(_now);
      }
      await storage.reviewLaunchCount.set((storage.reviewLaunchCount() ?? 0) + 1);
    } catch (e) {
      debugPrint('StoreReviewService: recordLaunch failed — $e');
    }
  }

  /// Shows the store's rating prompt after [_settle] if every gate passes.
  /// Fire-and-forget: it never throws and never blocks the caller.
  ///
  /// [trigger] names the happy moment, for analytics only.
  ///
  /// [spends] is the once-per-install flag of a moment that comes around again
  /// and again (see [searchFoundSomething]). It is set only where the prompt is
  /// actually requested, so a moment the gates turned away — too new an
  /// install, asked already, kill switch — keeps its chance for next time
  /// instead of spending it on a prompt nobody saw.
  void maybeAsk({required String trigger, BaseStorage<bool?>? spends}) {
    if (kIsWeb || _askedThisRun || !_config.isStoreReviewEnabled) return;
    if (!_forced && !_due) return;
    // Claimed now, not after the delay: two moments a second apart must not
    // both get through the gate.
    _askedThisRun = true;
    unawaited(_ask(trigger, spends));
  }

  /// A search that found something, now that the searcher has moved on. Asked
  /// on the way out, not over the results they were still reading.
  ///
  /// Once per install: someone searches every week, and the store prompt is
  /// not a weekly event. A blocked ask costs nothing — the next successful
  /// search tries again.
  Future<void> searchFoundSomething() async {
    if (kIsWeb) return;
    try {
      final asked = _storage.reviewSearchAsked;
      if (asked() == true) return;
      maybeAsk(trigger: 'search_found', spends: asked);
    } catch (e) {
      debugPrint('StoreReviewService: searchFoundSomething failed — $e');
    }
  }

  /// Counts a detail page the user opened and left, and asks once this install
  /// has explored [RemoteConfigService.storeReviewDetailViews] different ones
  /// — someone reading a third activity is getting something out of the app.
  ///
  /// [kind] and [id] together name the page (`'class'`/`'event'` plus its id),
  /// so three visits to one activity count as the one page they are.
  Future<void> detailPageExplored({
    required String kind,
    required String id,
  }) async {
    if (kIsWeb || id.isEmpty) return;
    try {
      final storage = _storage;
      if (storage.reviewDetailsAsked() == true) return;

      final needed = _config.storeReviewDetailViews;
      final seen = storage.reviewDetailsSeen()?.cast<String>().toList() ?? [];
      final page = '$kind:$id';
      // Stops at [needed] entries: with the ask not yet due, this list would
      // otherwise grow for as long as the user keeps browsing.
      if (seen.length < needed && !seen.contains(page)) {
        seen.add(page);
        await storage.reviewDetailsSeen.set(seen);
      }
      if (seen.length < needed) return;

      maybeAsk(
        trigger: 'details_explored',
        spends: storage.reviewDetailsAsked,
      );
    } catch (e) {
      debugPrint('StoreReviewService: detailPageExplored failed — $e');
    }
  }

  Future<void> _ask(String trigger, [BaseStorage<bool?>? spends]) async {
    await Future<void>.delayed(_settle);
    try {
      // Not over the lock screen or the app switcher.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed) {
        _askedThisRun = false;
        return;
      }
      if (!await _review.isAvailable()) return;

      final storage = _storage;
      await storage.reviewLastAskedAt.set(_now);
      await storage.reviewLastAskedVersion.set(_config.currentVersion);
      await spends?.set(true);
      await _review.requestReview();
      // "Requested", not "shown": neither store says whether the prompt
      // appeared or what was given.
      unawaited(getIt<AnalyticsService>().logEvent(
        'store_review_requested',
        params: {'trigger': trigger},
      ));
    } catch (e) {
      debugPrint('StoreReviewService: requestReview failed — $e');
    }
  }

  /// The Profile "Rate the app" row, same as the Wisdom app's: the native
  /// prompt when the store offers it, the store page when it does not.
  ///
  /// Skips every gate in [maybeAsk] — the person asked. Caveat: once the
  /// store's own quota is spent, `isAvailable()` still says true and the
  /// prompt silently does not appear, so a tap can do nothing.
  Future<void> rateFromButton() async {
    try {
      unawaited(getIt<AnalyticsService>().logEvent('rate_app_tapped'));
      if (await _review.isAvailable()) {
        await _review.requestReview();
      } else {
        await openStoreListing();
      }
    } catch (e) {
      debugPrint('StoreReviewService: rateFromButton failed — $e');
    }
  }

  /// The store page itself.
  Future<void> openStoreListing() async {
    try {
      await _review.openStoreListing(appStoreId: appStoreId);
    } catch (e) {
      debugPrint('StoreReviewService: openStoreListing failed — $e');
    }
  }

  /// Whether this install has used the app enough, and been left alone long
  /// enough, to be asked.
  bool get _due {
    final storage = _storage;
    final now = _now;

    final firstLaunch = storage.reviewFirstLaunchAt();
    if (firstLaunch == null) return false;
    if (now - firstLaunch < _days(_config.storeReviewMinDays)) return false;

    if ((storage.reviewLaunchCount() ?? 0) < _config.storeReviewMinLaunches) {
      return false;
    }

    // Once per version: a rating is about the app as it is now.
    if (storage.reviewLastAskedVersion() == _config.currentVersion) {
      return false;
    }

    final lastAsked = storage.reviewLastAskedAt();
    if (lastAsked != null &&
        now - lastAsked < _days(_config.storeReviewCooldownDays)) {
      return false;
    }
    return true;
  }

  static int get _now => DateTime.now().millisecondsSinceEpoch;

  static int _days(int days) => Duration(days: days).inMilliseconds;
}
