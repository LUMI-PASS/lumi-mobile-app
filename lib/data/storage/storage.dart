import 'package:lumi_pass/common/base/base_storage.dart';
import 'package:lumi_pass/data/base_model/token/tokens.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class Storage {
  Storage(this._box);

  final Box _box;

  @FactoryMethod(preResolve: true)
  static Future<Storage> create() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TokensImplAdapter());

    final box = await Hive.openBox('storage');
    return Storage(box);
  }

  BaseStorage<bool> get showOnboard => BaseStorage(_box, 'showOnboard');

  BaseStorage<String> get userId => BaseStorage(_box, 'user_id');

  BaseStorage<String> get parentId => BaseStorage(_box, 'parent_id');

  BaseStorage<Tokens> get tokens => BaseStorage(_box, 'tokens');

  BaseStorage<int> get code => BaseStorage(_box, 'code');

  BaseStorage<String> get codeHash => BaseStorage(_box, 'codeHash');

  BaseStorage<String> get deviceToken => BaseStorage(_box, 'device_token');

  /// A random id generated once per install and never sent anywhere but our
  /// own API. NOT an identity — it exists so two taps a second apart can be
  /// recognised as one, and so an unauthenticated write has something to
  /// bound. Cleared with the app's data, like everything else in this box.
  BaseStorage<String?> get installId => BaseStorage(_box, 'install_id');

  /// An invite code waiting to be applied, with when it arrived (ms since
  /// epoch) and how (`link` | `typed`). See [PendingReferralPolicy].
  ///
  /// Device-scoped, NOT account-scoped, and deliberately left alone by
  /// [logout]: the invite is clicked before there is an account at all, and
  /// the person who clicked it may sign in as someone else next. It expires on
  /// its own after seven days instead.
  BaseStorage<String?> get pendingReferralCode =>
      BaseStorage(_box, 'pending_referral_code');

  BaseStorage<int?> get pendingReferralAt =>
      BaseStorage(_box, 'pending_referral_at');

  BaseStorage<String?> get pendingReferralOrigin =>
      BaseStorage(_box, 'pending_referral_origin');

  BaseStorage<String?> get currencyCode => BaseStorage(_box, 'currencyCode');

  BaseStorage<String?> get localeCode => BaseStorage(_box, 'localeCode');

  /// User theme override for the redesigned screens: 'system' | 'light' | 'dark'.
  BaseStorage<String?> get themeMode => BaseStorage(_box, 'themeMode');

  BaseStorage<bool> get needsOnboarding => BaseStorage(_box, 'needsOnboarding');

  /// A new account still owes its answer to "what are you looking for?" —
  /// set when it signs in, cleared when it answers. Kept on disk so closing
  /// the app on that screen does not let the question go unasked.
  BaseStorage<bool> get interestsOwed => BaseStorage(_box, 'interestsOwed');

  /// The tariffs are owed: both halves of the moment have landed and they have
  /// not been put on screen yet. Set by [TariffsIntroTrigger], cleared by
  /// `showTariffsIntroIfDue` as it shows them. Kept on disk so an app closed
  /// in between still shows them on the next launch.
  BaseStorage<bool> get tariffsIntroOwed =>
      BaseStorage(_box, 'tariffsIntroOwed');

  /// Whether this account has opened and left a detail page — half of what the
  /// tariffs intro waits for. See [TariffsIntroTrigger].
  BaseStorage<bool?> get tariffsIntroDetailSeen =>
      BaseStorage(_box, 'tariffs_intro_detail_seen');

  /// Whether this account has run a search or applied a filter — the other
  /// half. See [TariffsIntroTrigger].
  BaseStorage<bool?> get tariffsIntroSearchSeen =>
      BaseStorage(_box, 'tariffs_intro_search_seen');

  /// Whether the tariffs intro has been shown. Once per account: it is an
  /// introduction, and the shelf is a tab of its own afterwards.
  BaseStorage<bool?> get tariffsIntroShown =>
      BaseStorage(_box, 'tariffs_intro_shown');

  BaseStorage<String> get pendingPhone => BaseStorage(_box, 'pendingPhone');

  /// The logged-in user's phone number, persisted for the whole session
  /// (unlike [pendingPhone], which is transient onboarding state). Used to
  /// stamp every analytics event with the user's phone.
  BaseStorage<String> get userPhone => BaseStorage(_box, 'user_phone');

  /// Booking-intent events not yet accepted by the backend.
  ///
  /// Persisted rather than held in memory because the whole point of the
  /// signal is a user who lost interest and left — quite possibly closing the
  /// app, quite possibly on no connection. See [InterestReporter].
  BaseStorage<List> get pendingInterestEvents =>
      BaseStorage(_box, 'pending_interest_events');

  /// The shop basket, as a list of `{product_id, count}` maps.
  ///
  /// Local and not server-side: a basket is a scratchpad, and the server has
  /// no idea one exists — `POST /api/shop/checkout` takes the whole thing in
  /// one call. Persisting it here means closing the app does not empty it,
  /// which is the behaviour every store has trained people to expect.
  BaseStorage<List> get shopCart => BaseStorage(_box, 'shop_cart');

  /// Activities the user last opened from the search screen, newest first, as
  /// their raw `HomClass` JSON.
  ///
  /// Persisted so the search screen has something of the user's own to open on
  /// instead of firing an unfiltered catalog query nobody asked for — see
  /// [RecentSearchStore].
  BaseStorage<List> get recentSearchClasses =>
      BaseStorage(_box, 'recent_search_classes');

  /// The ids of the activities the user SAVED — the "Saqlanganlar" shelf.
  ///
  /// A cache, not the shelf: that lives on the server, one per account (see
  /// [SavedActivityStore]). Kept so the hearts tint on the first frame of a
  /// cold start, and cleared on logout because it belongs to the account.
  BaseStorage<List> get savedActivityIds =>
      BaseStorage(_box, 'saved_activity_ids');

  /// The ids of the CENTRES the user saved — the other half of the same
  /// shelf, cached and cleared for the same reasons.
  BaseStorage<List> get savedBranchIds => BaseStorage(_box, 'saved_branch_ids');

  BaseStorage<String> get parentName => BaseStorage(_box, 'parentName');

  /// Path of the parent's avatar on this device. The backend has no endpoint
  /// for a parent photo yet, so the picked file is kept locally and shown
  /// from here; swap this for the server URL once the upload exists.
  BaseStorage<String?> get avatarPath => BaseStorage(_box, 'avatarPath');

  BaseStorage<String> get childName => BaseStorage(_box, 'childName');

  BaseStorage<int> get childAge => BaseStorage(_box, 'childAge');

  /// Whether the full-screen packet ad has already been shown.
  ///
  /// An interstitial earns at most one showing. Set the moment we decide to
  /// show it rather than when it is dismissed, so an app killed mid-ad does not
  /// bring it back on the next launch — being shown an ad twice because the
  /// phone rang is worse than missing the second half of one.
  ///
  /// A single flag, so it covers the packet ad as a whole rather than one
  /// campaign: a SECOND campaign will not re-show it to someone who has seen
  /// the first. Key this by campaign id (or clear it on a new slug) if
  /// marketing ever needs to run a second interstitial.
  BaseStorage<bool> get isAdSeen => BaseStorage(_box, 'is_ad_seen');

  /// Whether we have already shown the OS location prompt once.
  ///
  /// The home feed asks for location on the user's first visit and never again:
  /// re-prompting each launch is what pushes people into denying permanently.
  /// A refusal just means the feed is ordered from the centre of Tashkent; if
  /// they later grant it in Settings, the permission check picks that up
  /// without this flag being involved.
  BaseStorage<bool> get locationAsked => BaseStorage(_box, 'locationAsked');

  /// Whether the user dismissed the "add your name and child" prompt that sits
  /// above the bottom nav. Persisted, so once it is closed it stays closed
  /// across launches — the profile details are a nice-to-have, not a gate.
  BaseStorage<bool> get profilePromptDismissed =>
      BaseStorage(_box, 'profilePromptDismissed');

  /// The `latest_app_version` the user last tapped "Later" on in the optional
  /// update sheet. The sheet stays quiet until the console names a newer one.
  /// Device-level, not account-level, so it survives a sign-out.
  BaseStorage<String?> get updateSkippedVersion =>
      BaseStorage(_box, 'updateSkippedVersion');

  // Store-rating prompt bookkeeping (see StoreReviewService). Device-level and
  // deliberately left alone by [logout], like [updateSkippedVersion]: signing
  // in as someone else does not make the phone a fresh install.

  /// When this install was first opened, ms since epoch.
  BaseStorage<int?> get reviewFirstLaunchAt =>
      BaseStorage(_box, 'review_first_launch_at');

  /// Cold starts counted since install.
  BaseStorage<int?> get reviewLaunchCount =>
      BaseStorage(_box, 'review_launch_count');

  /// When the store prompt was last requested, ms since epoch.
  BaseStorage<int?> get reviewLastAskedAt =>
      BaseStorage(_box, 'review_last_asked_at');

  /// The app version the store prompt was last requested on.
  BaseStorage<String?> get reviewLastAskedVersion =>
      BaseStorage(_box, 'review_last_asked_version');

  /// Whether the "a search found something" moment has already spent its one
  /// ask. See [StoreReviewService.searchFoundSomething] — the moment comes
  /// around at every search, so it is offered once per install.
  BaseStorage<bool?> get reviewSearchAsked =>
      BaseStorage(_box, 'review_search_asked');

  /// The detail pages this install has opened and left, as `'<kind>:<id>'`
  /// strings — distinct ones, since opening the same activity three times is
  /// not exploring three. Stops growing once the ask is spent.
  BaseStorage<List> get reviewDetailsSeen =>
      BaseStorage(_box, 'review_details_seen');

  /// Whether the "explored a few detail pages" moment has spent its one ask.
  BaseStorage<bool?> get reviewDetailsAsked =>
      BaseStorage(_box, 'review_details_asked');

  /// The buyer's last-used payment rail ('payme'|'click'|'uzum'|'card'), so the
  /// booking sheet can pre-select it on the next checkout.
  BaseStorage<String?> get lastPaymentRail =>
      BaseStorage(_box, 'lastPaymentRail');

  /// When the last rail was a saved card, its WLCM cardId token so the same
  /// card is re-selected next time.
  BaseStorage<String?> get lastSavedCardId =>
      BaseStorage(_box, 'lastSavedCardId');

  /// Wipes everything that belongs to the account being left.
  ///
  /// This box outlives the session, so anything not cleared here bleeds into the
  /// *next* person to sign in on this device: they were greeted by the previous
  /// user's name, kept their avatar, and never saw the "add your name" prompt
  /// because the old account had already answered it. Session keys (tokens) and
  /// profile keys (name, child, avatar) and the once-per-user UI flags all go.
  Future<void> logout() async {
    // Session.
    await tokens.set(null);
    await code.set(null);
    await codeHash.set(null);
    await deviceToken.set(null);
    await userId.set(null);
    await userPhone.set(null);

    // Who they were.
    await parentName.set(null);
    await childName.set(null);
    await childAge.set(null);
    await avatarPath.set(null);

    // What they'd bought.
    await lastPaymentRail.set(null);
    await lastSavedCardId.set(null);
    await savedActivityIds.set(null);
    await savedBranchIds.set(null);

    // Once-per-user prompts — the next user hasn't seen them.
    await needsOnboarding.set(null);
    await interestsOwed.set(null);
    await tariffsIntroOwed.set(null);
    await tariffsIntroDetailSeen.set(null);
    await tariffsIntroSearchSeen.set(null);
    await tariffsIntroShown.set(null);
    await profilePromptDismissed.set(null);
    await isAdSeen.set(null);

    // NOT cleared: installId, pendingReferral* — those belong to the device,
    // not to the account being left.
  }
// BaseStorage<String> get username => BaseStorage(_box, 'username');
//
// BaseStorage<String> get imagePath => BaseStorage(_box, 'imagePath');
//
// BaseStorage<int> get tsjId => BaseStorage(_box, 'tsjId');
//
// BaseStorage<String> get deviceToken => BaseStorage(_box, 'device_token');
}
