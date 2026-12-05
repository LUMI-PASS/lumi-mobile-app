import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lumi_pass/data/service/remote_config_service.dart';

/// The home screen icons this app can show. The wire value is what the
/// native sides (`AppIconChannel.swift`, `AppIconSwitcher.kt`) understand.
enum AppIcon {
  standard('default'),
  newYear('new_year');

  const AppIcon(this.key);
  final String key;
}

/// Keeps the home screen icon in step with Remote Config `new_year_enabled`:
/// true → the New Year icon, false/missing → the usual one.
///
/// Ported from Wisdom. iOS: the alternate icon `AppIconNewYear`, which iOS
/// only lets the app change while it is in the foreground (and confirms with
/// its own alert every time), so a change that arrives in the background is
/// retried on the next resume. Android: launcher aliases `.MainActivity` /
/// `.NewYearIcon`, swapped natively once the user leaves the app.
class AppIconService with WidgetsBindingObserver {
  AppIconService._();

  static final instance = AppIconService._();

  static const _channel = MethodChannel('lumi_pass/app_icon');

  bool _started = false;
  bool _busy = false;
  bool _again = false;

  void start() {
    if (_started || kIsWeb || !(Platform.isIOS || Platform.isAndroid)) return;
    _started = true;
    final config = RemoteConfigService.instance;
    config.newYearEnabled.addListener(_sync);
    // A loaded `false` fires no change on the flag, but must still put the
    // usual icon back after the season.
    config.newYearLoaded.addListener(_sync);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_sync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_sync());
  }

  Future<void> _sync() async {
    final config = RemoteConfigService.instance;
    // Before Remote Config has loaded the flag is only a placeholder `false`.
    if (!config.newYearLoaded.value) return;
    if (_busy) {
      _again = true; // the flag moved mid-call: check once more after
      return;
    }
    _busy = true;
    try {
      final wanted =
          config.newYearEnabled.value ? AppIcon.newYear : AppIcon.standard;
      // Android answers with the icon it will show once the app is left (a
      // queued switch counts), iOS with the one on screen.
      final shown = await _channel.invokeMethod<String>('getIcon');
      // Ask only on a real change: iOS shows an alert every time.
      if (shown == wanted.key) return;
      if (Platform.isIOS &&
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return; // retried in didChangeAppLifecycleState
      }
      await _channel.invokeMethod<void>('setIcon', {'icon': wanted.key});
      debugPrint('AppIcon: requested ${wanted.key} (was $shown)');
    } catch (e) {
      debugPrint('AppIcon: switch failed: $e');
    } finally {
      _busy = false;
      if (_again) {
        _again = false;
        unawaited(_sync());
      }
    }
  }
}
