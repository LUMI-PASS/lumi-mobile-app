import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/common/gen/assets.gen.dart';
import 'package:lumi_pass/common/styles/app_colors.dart';
import 'package:lumi_pass/common/widget/gift_countdown_text.dart';
import 'package:lumi_pass/presentation/app/main/subscreens/home/widgets/home_feed_inserts.dart';

void main() {
  test('the countdown keeps hours past a day and stops at zero', () {
    expect(formatCountdown(const Duration(hours: 23, minutes: 59, seconds: 7)),
        '23:59:07');
    expect(formatCountdown(const Duration(hours: 48)), '48:00:00');
    expect(formatCountdown(const Duration(seconds: -5)), '00:00:00');
  });

  // The ticket's height is fixed, so the countdown must fit it — including on
  // a narrow phone with enlarged text and a title that wraps.
  for (final (width, scale) in [(414.0, 1.0), (320.0, 1.0), (320.0, 1.3)]) {
    testWidgets('the ticket holds a countdown at $width wide, text x$scale',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ScreenUtilInit(
        designSize: const Size(414, 896),
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(width, 800),
              textScaler: TextScaler.linear(scale),
            ),
            child: Scaffold(
              body: HomeTicketBanner(
                color: AppColors.coinGold,
                onColor: AppColors.ink,
                title: '+10 Lumi Coin в подарок',
                subtitle: 'Купите первый пакет, пока идёт время',
                art: Assets.images.banner.bannerCoins,
                footer: GiftCountdownPill(
                  endsAt: DateTime.now().add(const Duration(hours: 23)),
                  color: AppColors.ink,
                  onColor: AppColors.coinGold,
                ),
                onTap: () {},
              ),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
