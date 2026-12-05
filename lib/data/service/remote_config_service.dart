import 'package:flutter/foundation.dart'
    show
        ValueNotifier,
        debugPrint,
        defaultTargetPlatform,
        kIsWeb,
        TargetPlatform;
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RemoteConfigService {
  RemoteConfigService._();
  static final RemoteConfigService _instance = RemoteConfigService._();
  static RemoteConfigService get instance => _instance;

  FirebaseRemoteConfig? _remoteConfig;
  String _currentVersion = '';
  bool _initialized = false;

  bool get isInReview {
    if (!_initialized || _remoteConfig == null) return false;
    final reviewVersion = _remoteConfig!.getString('is_in_review').trim();
    return reviewVersion.isNotEmpty && reviewVersion == _currentVersion;
  }

  // ─── Support contacts ──────────────────────────────────────────────────────
  // Held in Remote Config, not in the binary: support moves to another operator
  // or another Telegram account without an app release. Both ship with a
  // default so a cold start with no fetch (or no network) still has something
  // to offer — and an empty value in the console hides that option outright.

  /// Support's Telegram, as a username (`lumipass_support`), a `@username`, or
  /// a full `https://t.me/...` link — whatever the console holds. Normalized
  /// into a URL by [supportTelegramUrl].
  static const _defaultTelegram = 'lumipass_support';

  /// Support's phone in international form.
  static const _defaultPhone = '+998957117000';

  String get _telegramRaw => _string('support_telegram', _defaultTelegram);

  String get supportPhone => _string('support_phone', _defaultPhone);

  /// Empty when the console blanks the value — the caller hides the option.
  String get supportTelegramUrl {
    final raw = _telegramRaw;
    if (raw.isEmpty) return '';
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    return 'https://t.me/${raw.replaceFirst('@', '')}';
  }

  /// What the Telegram row shows: `@username`, or the link itself when the
  /// console holds a full URL (a group invite, say).
  String get supportTelegramLabel {
    final raw = _telegramRaw;
    if (raw.isEmpty) return '';
    if (raw.startsWith('http')) return raw;
    return raw.startsWith('@') ? raw : '@$raw';
  }

  bool get hasSupportTelegram => supportTelegramUrl.isNotEmpty;
  bool get hasSupportPhone => supportPhone.isNotEmpty;

  // ─── Lumi Shop ─────────────────────────────────────────────────────────────

  /// Whether the merch shop is offered at all.
  ///
  /// **Ships OFF.** The shop is a storefront with real stock behind it and a
  /// delivery team answering the phone; it should open when someone decides it
  /// opens, not the moment a build reaches a device. Flipping
  /// `shop_enabled` to true in the Firebase console turns it on everywhere
  /// without a release — and back off just as fast if the catalog empties or
  /// deliveries have to pause.
  ///
  /// This hides the ENTRY POINTS (the profile row, the wallet's "spend your
  /// coins" card, the deep links). It is not a security control: the API stays
  /// reachable and an order already placed is unaffected, which is the correct
  /// behaviour — switching the shop off must not strand a delivery someone has
  /// already paid for.
  bool get isShopEnabled => _bool('shop_enabled', false);

  // ─── Full-screen packet ad ─────────────────────────────────────────────────

  /// Whether the Lumi Start packet gets a full-screen ad on launch.
  ///
  /// **Ships OFF.** An interstitial is the most intrusive placement the app
  /// has — it stands between someone and the screen they opened the app for —
  /// so it goes up when marketing decides it goes up, not the moment a build
  /// reaches a device. Flip `promo_ad_enabled` in the Firebase console to run
  /// it, and back off the moment the campaign ends or it starts costing more
  /// goodwill than it earns.
  ///
  /// OFF is also the only safe fallback: a cold start with no network cannot
  /// read the console, and the wrong answer there is showing an ad for a
  /// campaign that may be over rather than showing none.
  ///
  /// This is the gate, not the whole condition. The ad also needs a campaign
  /// actually on sale, a buyer who does not already hold a pass, and an unset
  /// `is_ad_seen` — see `maybeShowPacketAd`. Turning the key off hides it
  /// everywhere; turning it on does NOT re-show it to someone who has already
  /// seen it.
  bool get isPacketAdEnabled => _bool('promo_ad_enabled', false);

  // ─── Store rating prompt ───────────────────────────────────────────────────
  // See StoreReviewService. Ships ON: the prompt is the stores' own, rate-
  // limited by them, and only ever follows a moment that went well. The switch
  // is there to stop it fast if it ever shows up somewhere it should not.

  bool get isStoreReviewEnabled => _bool('store_review_enabled', true);

  /// Days since the first launch before the first ask.
  int get storeReviewMinDays => _int('store_review_min_days', 3);

  /// Cold starts before the first ask.
  int get storeReviewMinLaunches => _int('store_review_min_launches', 3);

  /// Days between two asks (Apple caps it at three a year on top of this).
  int get storeReviewCooldownDays => _int('store_review_cooldown_days', 120);

  /// Distinct detail pages an install has to open and leave before the
  /// "explored a few pages" moment asks. See
  /// [StoreReviewService.detailPageExplored].
  int get storeReviewDetailViews => _int('store_review_detail_views', 3);

  // ─── New Year theme ────────────────────────────────────────────────────────

  /// `new_year_enabled` from the console: snow on Home and Profile, the New
  /// Year countdown card and the New Year app icon. **Ships OFF**: missing,
  /// empty or false hides all of it.
  ///
  /// A notifier rather than a getter so the theme turns on and off live: it is
  /// refreshed after every activate, including the realtime updates
  /// [init] subscribes to, and the widgets listening to it rebuild.
  final ValueNotifier<bool> newYearEnabled = ValueNotifier(false);

  /// False until [newYearEnabled] holds a value actually read from Remote
  /// Config. Before that its `false` is only the starting placeholder, and the
  /// app icon switch must not act on it: on Android that queued the usual icon
  /// over the New Year one (Wisdom hit this).
  final ValueNotifier<bool> newYearLoaded = ValueNotifier(false);

  /// Debug-only override for trying the theme without the console:
  /// `--dart-define=NEW_YEAR_FORCE=true`. Release builds ignore it.
  static const _forceNewYear = bool.fromEnvironment('NEW_YEAR_FORCE') &&
      !bool.fromEnvironment('dart.vm.product');

  void _refreshNewYear() {
    newYearEnabled.value =
        _forceNewYear || (_remoteConfig?.getBool('new_year_enabled') ?? false);
    newYearLoaded.value = true;
  }

  // ─── Yandex MapKit key ─────────────────────────────────────────────────────
  // MapKit is handed its key natively — `MainApplication.onCreate` on Android,
  // `didFinishLaunchingWithOptions` on iOS — and both run before Dart does, so
  // no Remote Config value can reach MapKit in time for the launch it was
  // fetched on. What [init] does instead is cache the resolved key in
  // shared_preferences, where the native bootstrap reads it on the *next* cold
  // start. The MapKit locale already works this way for the same reason; see
  // docs/YANDEX_MAP_MIGRATION.md §6.3.
  //
  // So: rotating the key in the console takes effect one cold start later, but
  // without an app release.
  //
  // A non-empty console value beats the build-time key (`yandexMapkitKey` in
  // key.properties, `YANDEX_MAPKIT_KEY` in Secrets.xcconfig) — that is the
  // point of holding it here. Blank the value in the console to hand control
  // back to the build.

  /// The key compiled into the app, used until Remote Config has been read at
  /// least once. It is bound to `uz.lumi.mobileapp` and the registered iOS
  /// bundle id in the Yandex dashboard, so it is a client identifier rather
  /// than a secret — it has to ship in the binary either way.
  static const _defaultYandexMapKitKey = '17bb5f1b-73ed-4764-a574-6fb23e4079b3';

  /// The shared_preferences key the native side reads (namespaced `flutter.`
  /// there — `flutter.yandex_mapkit_key`).
  static const _yandexMapKitKeyPref = 'yandex_mapkit_key';

  /// Empty when the console blanks the value, which is how the build-time key
  /// is put back in charge.
  String get yandexMapKitKey =>
      _string('yandex_mapkit_key', _defaultYandexMapKitKey);

  // ─── App update gate ───────────────────────────────────────────────────────
  // Two version floors decide, per installed build, whether the user is shown
  // nothing, a dismissible "there is a new version" sheet, or a blocking
  // update screen. Both are plain version strings ("2.1.0") in the console:
  //
  //   installed <  min_supported_version                  → forced update
  //   min_supported_version <= installed < latest_app_version → optional update
  //   otherwise                                            → nothing
  //
  // Leaving both keys empty (the shipped default) turns the whole gate off, so
  // a console that was never filled in can never lock anyone out.

  static const _defaultStoreLinkAndroid =
      'https://play.google.com/store/apps/details?id=uz.lumi.mobileapp';
  static const _defaultStoreLinkIos =
      'https://apps.apple.com/uz/app/lumipass/id6761327966';

  /// Builds below this must update before they can use the app. Empty = off.
  String get minSupportedVersion => _string('min_supported_version', '');

  /// Newest build in the stores. Anything older (but still supported) gets the
  /// dismissible sheet. Empty = no optional prompt.
  String get latestAppVersion => _string('latest_app_version', '');

  /// Optional console-authored subtitle ("what's new"), shown in place of the
  /// built-in localized copy when set. Empty = use the app's own text.
  String get updateDescription => _string('update_description', '');

  /// Where the update button sends the user, per store.
  String get storeLink {
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final key = isIos ? 'store_link_ios' : 'store_link_android';
    final fallback = isIos ? _defaultStoreLinkIos : _defaultStoreLinkAndroid;
    final value = _string(key, fallback);
    return value.isEmpty ? fallback : value;
  }

  /// The installed build's version ("2.0.5"), read once at [init].
  String get currentVersion => _currentVersion;

  /// Remote value, trimmed. [fallback] covers the case where Remote Config
  /// never initialized at all; once it has, the registered defaults already
  /// stand in until the first fetch lands — and a value the console blanks on
  /// purpose comes back empty, which is how an option gets hidden.
  String _string(String key, String fallback) {
    if (!_initialized || _remoteConfig == null) return fallback;
    return _remoteConfig!.getString(key).trim();
  }

  /// Remote flag. [fallback] covers Remote Config never initializing — no
  /// network on a cold start, or Firebase unavailable — and for a feature
  /// switch that fallback must be the SAFE answer, not the convenient one.
  bool _bool(String key, bool fallback) {
    if (!_initialized || _remoteConfig == null) return fallback;
    return _remoteConfig!.getBool(key);
  }

  /// Remote non-negative int. A negative console value is a typo, not a
  /// setting, so it falls back too.
  int _int(String key, int fallback) {
    if (!_initialized || _remoteConfig == null) return fallback;
    final value = _remoteConfig!.getInt(key);
    return value < 0 ? fallback : value;
  }

  Future<void> init() async {
    if (_initialized) return;

    final packageInfo = await PackageInfo.fromPlatform();
    _currentVersion = packageInfo.version;

    // True once the values activated on an earlier launch are readable. Only
    // then is `new_year_enabled` a real answer rather than its default.
    var stored = false;
    try {
      _remoteConfig = FirebaseRemoteConfig.instance;

      await _remoteConfig?.setDefaults({
        'is_in_review': '',
        'support_telegram': _defaultTelegram,
        'support_phone': _defaultPhone,
        'min_supported_version': '',
        'latest_app_version': '',
        'update_description': '',
        'store_link_android': _defaultStoreLinkAndroid,
        'store_link_ios': _defaultStoreLinkIos,
        'yandex_mapkit_key': _defaultYandexMapKitKey,
        // Registered so the value is defined before the first fetch lands;
        // without it `getBool` answers false anyway, but only by accident.
        'shop_enabled': false,
        'promo_ad_enabled': false,
        'store_review_enabled': true,
        'store_review_min_days': 3,
        'store_review_min_launches': 3,
        'store_review_cooldown_days': 120,
        'store_review_detail_views': 3,
        'new_year_enabled': false,
      });

      await _remoteConfig?.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(minutes: 5),
      ));

      // The values activated on the previous launch load from disk in the
      // background on iOS; read before that and every key is its default.
      // Wisdom's New Year icon flipped to the usual one and straight back
      // (two system alerts) until it waited for this.
      await _remoteConfig?.ensureInitialized();
      stored = _remoteConfig != null;
      await _remoteConfig?.fetchAndActivate();
    } catch (_) {}

    _initialized = true;
    // Never mark the flag loaded on a guess. If Remote Config did not come up
    // (no Firebase, or the saved values could not be read) its `false` is
    // only the default, and acting on it would put the usual icon back in the
    // middle of the season. The realtime listener marks it once a value does
    // arrive. A failed fetch alone is fine: the saved values stand.
    if (stored || _forceNewYear) _refreshNewYear();
    _listenForUpdates();

    // Only once Remote Config actually came up: with no `_remoteConfig` every
    // read returns the compiled-in fallback, and writing that to the cache
    // would overwrite a perfectly good build-time key with a guess.
    if (_remoteConfig != null) await _cacheYandexMapKitKey();
  }

  /// Realtime Remote Config: a console change is activated as soon as it is
  /// published, so the New Year switch takes effect without a relaunch. Not on
  /// web, where the plugin has no realtime stream.
  void _listenForUpdates() {
    final rc = _remoteConfig;
    if (rc == null || kIsWeb) return;
    try {
      rc.onConfigUpdated.listen(
        (_) async {
          try {
            await rc.activate();
            _refreshNewYear();
          } catch (e) {
            debugPrint('RemoteConfig activate failed: $e');
          }
        },
        onError: (Object e) => debugPrint('RemoteConfig realtime error: $e'),
      );
    } catch (e) {
      debugPrint('RemoteConfig realtime unavailable: $e');
    }
  }

  /// Leaves the MapKit key where the native bootstrap can find it on the next
  /// cold start. Clearing it on an empty console value is what lets the
  /// build-time key take back over.
  Future<void> _cacheYandexMapKitKey() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = yandexMapKitKey;
      if (key.isEmpty) {
        await prefs.remove(_yandexMapKitKeyPref);
      } else if (prefs.getString(_yandexMapKitKeyPref) != key) {
        await prefs.setString(_yandexMapKitKeyPref, key);
      }
    } catch (_) {}
  }
}
