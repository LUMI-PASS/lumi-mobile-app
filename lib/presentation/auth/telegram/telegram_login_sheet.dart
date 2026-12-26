import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/styles/app_text_styles.dart';
import 'package:lumi_pass/common/widget/auth/gradient_button.dart';
import 'package:lumi_pass/presentation/auth/telegram/telegram_web_login.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Telegram's login page in a sheet over the login screen.
///
/// The page stays open while the user confirms in the Telegram app, so it can
/// finish the login when they come back.
class TelegramLoginSheet extends StatefulWidget {
  const TelegramLoginSheet({super.key, required this.login});

  final TelegramWebLogin login;

  /// The address Telegram finished on, or null when the sheet was closed first.
  static Future<Uri?> show(BuildContext context, TelegramWebLogin login) =>
      showModalBottomSheet<Uri>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: context.colors.surface,
        barrierColor: AppColors.ink.withValues(alpha: 0.8),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        builder: (_) => TelegramLoginSheet(login: login),
      );

  @override
  State<TelegramLoginSheet> createState() => _TelegramLoginSheetState();
}

class _TelegramLoginSheetState extends State<TelegramLoginSheet> {
  late final WebViewController _controller;
  int _progress = 0;

  // Only the first page is covered by the loader; later steps swap in place.
  bool _loaded = false;
  bool _failed = false;

  // Both navigation callbacks can report the callback address: pop once.
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            // A redirect restarts the count: never go backwards.
            if (mounted && value > _progress) setState(() => _progress = value);
            if (_loaded) _matchTheme();
          },
          onPageStarted: (url) => _finishOn(Uri.tryParse(url)),
          onPageFinished: (_) async {
            await _matchTheme();
            await _openTelegramOnAndroid();
            if (mounted && !_failed) setState(() => _loaded = true);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame != true || _loaded || _finished) return;
            debugPrint('Telegram login page: ${error.description}');
            if (mounted) setState(() => _failed = true);
          },
          onNavigationRequest: _onNavigation,
        ),
      )
      ..loadRequest(widget.login.url);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.setBackgroundColor(context.colors.surface);
  }

  /// iPhone opens the Telegram app by itself; Android waits for a second tap
  /// on "Open Telegram", which this saves.
  Future<void> _openTelegramOnAndroid() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    await _run(
      'if (window.login_link && !window.directLinkOpened) openDirectLink();',
    );
  }

  /// The page follows the phone's dark mode, the app has its own theme: flip
  /// the page's dark rules to match and give it the sheet's colour.
  Future<void> _matchTheme() async {
    if (!mounted) return;
    final colors = context.colors;
    final isDark = colors.brightness == Brightness.dark;
    final rgb = colors.surface.toARGB32() & 0xFFFFFF;
    final hex = '#${rgb.toRadixString(16).padLeft(6, '0')}';
    await _run('''
(function () {
  for (const sheet of document.styleSheets) {
    let rules;
    try { rules = sheet.cssRules; } catch (e) { continue; }
    for (const rule of rules) {
      if (!rule.media) continue;
      if (rule.appDark || /prefers-color-scheme: *dark/.test(rule.media.mediaText)) {
        rule.appDark = true;
        rule.media.mediaText = '${isDark ? 'all' : 'not all'}';
      }
    }
  }
  if (document.body) {
    document.body.style.setProperty('background', '$hex', 'important');
  }
})();
''');
  }

  /// Both scripts are conveniences: the login works without them.
  Future<void> _run(String script) async {
    try {
      await _controller.runJavaScript(script);
    } catch (e) {
      debugPrint('Telegram login page script: $e');
    }
  }

  NavigationDecision _onNavigation(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;
    if (_finishOn(uri)) return NavigationDecision.prevent;
    if (uri.host == 'oauth.telegram.org' || !request.isMainFrame) {
      return NavigationDecision.navigate;
    }
    // The confirmation in the Telegram app (tg://) and the page's help link.
    if (uri.scheme == 'tg' || uri.scheme == 'https') _launchOutside(uri);
    return NavigationDecision.prevent;
  }

  Future<void> _launchOutside(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      // Telegram is not on this phone. The page stays, and the login can be
      // confirmed from another device.
      debugPrint('Telegram login: cannot open ${uri.scheme}: $e');
    }
  }

  bool _finishOn(Uri? uri) {
    if (uri == null || !TelegramWebLogin.isCallback(uri)) return false;
    if (!_finished && mounted) {
      _finished = true;
      Navigator.of(context).pop(uri);
    }
    return true;
  }

  void _retry() {
    setState(() {
      _failed = false;
      _progress = 0;
    });
    _controller.loadRequest(widget.login.url);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;

    return Padding(
      // The page has a phone-number step, which needs the keyboard.
      padding: EdgeInsets.only(bottom: keyboard),
      child: SizedBox(
        height: (media.size.height - media.padding.top - keyboard) * 0.94,
        child: Column(
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(top: 12.h, bottom: 16.h),
              decoration: BoxDecoration(
                color: colors.divider,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Assets.icons.telegram.svg(
                    width: 24.r,
                    height: 24.r,
                    colorFilter: const ColorFilter.mode(
                      AppColors.telegramBlue,
                      BlendMode.srcIn,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      'telegram_login_title'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          AppText.medium16.copyWith(color: colors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  WebViewWidget(
                    controller: _controller,
                    // The page's own scrolling wins over the sheet's drag.
                    gestureRecognizers: const {
                      Factory<OneSequenceGestureRecognizer>(
                        EagerGestureRecognizer.new,
                      ),
                    },
                  ),
                  if (_failed)
                    _PageError(onRetry: _retry)
                  else if (!_loaded)
                    _PageLoader(progress: _progress),
                ],
              ),
            ),
            SizedBox(height: keyboard > 0 ? 0 : media.padding.bottom),
          ],
        ),
      ),
    );
  }
}

class _PageLoader extends StatelessWidget {
  const _PageLoader({required this.progress});

  final int progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.surface,
      child: Center(
        child: SizedBox(
          width: 180.w,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: progress / 100),
            duration: const Duration(milliseconds: 250),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6.h,
              borderRadius: BorderRadius.circular(3.r),
              color: colors.primary,
              backgroundColor: colors.progressTrack,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageError extends StatelessWidget {
  const _PageError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.surface,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'telegram_login_page_failed'.tr(),
              textAlign: TextAlign.center,
              style: AppText.regular14.copyWith(color: colors.textSecondary),
            ),
            SizedBox(height: 24.h),
            GradientButton(text: 'retry'.tr(), onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
