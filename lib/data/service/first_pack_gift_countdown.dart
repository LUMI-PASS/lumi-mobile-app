import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:lumi_pass/common/router/app_link_opener.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/utils/new_coins_summary.dart';
import 'package:lumi_pass/data/service/interest_source.dart';
import 'package:lumi_pass/presentation/app/cubit/app_cubit.dart';

/// The first-pack gift's countdown OUTSIDE the app: a Lock Screen card on iOS
/// (a Live Activity), a pinned notification on Android.
///
/// It mirrors `AppCubit`'s coin summary and has no rules of its own. Only a
/// gift with a real deadline from the server (`first_pack_bonus_ends_at`) is
/// counted down — a gift without one never gets a timer, here or on Home.
///
/// iOS ends a Live Activity after about eight hours; the card comes back the
/// next time the app is opened while the gift still runs.
class FirstPackGiftCountdown with WidgetsBindingObserver {
  FirstPackGiftCountdown._();

  static final instance = FirstPackGiftCountdown._();

  static const _channel = MethodChannel('lumi_pass/gift_live_activity');
  static const _link = 'lumi://coins';
  static const _notificationId = 910024;
  static const _notificationChannel = 'lumi_gift';

  final _notifications = FlutterLocalNotificationsPlugin();

  AppCubit? _cubit;
  Timer? _expiry;
  String? _language;

  /// What is on the phone now, so the same card is not sent again on every
  /// unrelated change. Null = not known yet, '' = nothing showing.
  String? _shown;

  void start(AppCubit cubit) {
    if (_cubit != null || kIsWeb || !(Platform.isIOS || Platform.isAndroid)) {
      return;
    }
    _cubit = cubit;
    cubit.stream.listen((_) => _sync());
    WidgetsBinding.instance.addObserver(this);
    _sync();
    if (Platform.isAndroid) unawaited(_openIfLaunchedFromCountdown());
  }

  /// The card's texts are sent from here, so a new language re-sends them.
  void onLanguage(String code) {
    if (_language == code) return;
    _language = code;
    scheduleMicrotask(_sync);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    if (_summary?.firstPackBonusEndsAt == null) return;
    // Possibly hours later: iOS may have taken the card down, or the gift may
    // have been used on another phone.
    _shown = null;
    _sync();
    unawaited(_cubit?.syncNewCoins());
  }

  NewCoinsSummary? get _summary => _cubit?.buildable.newCoins;

  void _sync() {
    final coins = _summary;
    // Before the first answer nothing is known, and a card left from the last
    // run may still be right.
    if (coins == null) return;

    final endsAt = coins.hasFirstPackGift ? coins.firstPackBonusEndsAt : null;
    _expiry?.cancel();
    _expiry = null;
    if (endsAt != null) {
      _expiry = Timer(endsAt.difference(DateTime.now()), _onExpired);
    }

    final key = endsAt == null
        ? ''
        : '${coins.firstPackBonus}|${endsAt.millisecondsSinceEpoch}|$_language';
    if (key == _shown) return;
    _shown = key;
    unawaited(endsAt == null ? _end() : _show(coins.firstPackBonus, endsAt));
  }

  void _onExpired() {
    // Taken down at once, network or not; then the server has the last word.
    _cubit?.endFirstPackGift();
    unawaited(_cubit?.syncNewCoins());
  }

  Future<void> _show(int coins, DateTime endsAt) async {
    final title = 'home_gift_title'.tr(args: ['$coins']);
    try {
      if (Platform.isIOS) {
        await _channel.invokeMethod<bool>('show', {
          'endsAtMs': endsAt.millisecondsSinceEpoch,
          'deepLink': _link,
          'badge': '+$coins',
          'title': title,
          'subtitle': 'new_coins_feat_bonus_title'.tr(),
          'leftLabel': 'home_gift_left_label'.tr(),
          'buttonLabel': 'home_gift_cta'.tr(),
          'endedLabel': 'home_gift_ended'.tr(),
        });
        return;
      }
      final left = endsAt.difference(DateTime.now()).inMilliseconds;
      if (left <= 0) return;
      await _notifications.show(
        _notificationId,
        title,
        'home_gift_subtitle_timed'.tr(),
        NotificationDetails(
          android: AndroidNotificationDetails(
            _notificationChannel,
            'new_coins_feat_bonus_title'.tr(),
            icon: 'ic_stat_lumi',
            // Seen without a sound: it is shown again when the app opens.
            importance: Importance.low,
            priority: Priority.low,
            playSound: false,
            enableVibration: false,
            onlyAlertOnce: true,
            // Pinned while the gift runs, and gone at its deadline.
            ongoing: true,
            autoCancel: false,
            timeoutAfter: left,
            when: endsAt.millisecondsSinceEpoch,
            usesChronometer: true,
            chronometerCountDown: true,
            // On the lock screen too, texts included.
            visibility: NotificationVisibility.public,
            category: AndroidNotificationCategory.promo,
            color: AppColors.brandPurple,
          ),
        ),
        payload: jsonEncode({'deep_link': _link}),
      );
    } catch (e) {
      debugPrint('FirstPackGiftCountdown: show failed: $e');
    }
  }

  Future<void> _end() async {
    try {
      if (Platform.isIOS) {
        await _channel.invokeMethod<bool>('end');
      } else {
        await _notifications.cancel(_notificationId);
      }
    } catch (e) {
      debugPrint('FirstPackGiftCountdown: end failed: $e');
    }
  }

  /// A tap that started the app from cold: `PushNotificationManager`'s tap
  /// handler was not there to hear it.
  Future<void> _openIfLaunchedFromCountdown() async {
    try {
      final launch = await _notifications.getNotificationAppLaunchDetails();
      if (!(launch?.didNotificationLaunchApp ?? false)) return;
      if (launch?.notificationResponse?.id != _notificationId) return;
      await AppLinkOpener.open(_link, source: InterestSource.notification);
    } catch (e) {
      debugPrint('FirstPackGiftCountdown: launch details failed: $e');
    }
  }
}
