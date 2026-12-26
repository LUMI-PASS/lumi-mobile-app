import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/data/api_model/new_coins/new_coin_models.dart';
import 'package:lumi_pass/presentation/app/new_coins/widgets/new_coins_widgets.dart';

/// The two prices of a discounted pack, on the narrowest phone we support.
void main() {
  Future<List<InlineSpan>> struckThrough(
    WidgetTester tester, {
    num? oldPrice,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(extensions: const [AppColorScheme.light]),
          home: Scaffold(
            body: NewCoinPackHeader(
              pack: NewCoinPack(
                id: 'p1',
                kindKey: 'main',
                name: 'Start',
                price: 1089000,
                oldPrice: oldPrice,
                coins: 290,
                validDays: 90,
              ),
              tone: NewCoinTone.main(0),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    final found = <InlineSpan>[];
    for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
      text.text.visitChildren((span) {
        if (span.style?.decoration == TextDecoration.lineThrough) {
          found.add(span);
        }
        return true;
      });
    }
    return found;
  }

  testWidgets('the regular price is struck through', (tester) async {
    final spans = await struckThrough(tester, oldPrice: 1210000);
    expect(spans, hasLength(1));
    expect(
      spans.single.toPlainText().replaceAll(RegExp(r'\D'), ''),
      '1210000',
    );
  });

  testWidgets('the regular price sits over the one charged, and smaller',
      (tester) async {
    final spans = await struckThrough(tester, oldPrice: 1210000);
    Finder line(String digits) => find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText().replaceAll(RegExp(r'\D'), '').startsWith(
                    digits,
                  ),
        );
    expect(
      tester.getBottomLeft(line('1210000')).dy,
      lessThanOrEqualTo(tester.getTopLeft(line('1089000')).dy),
    );
    final charged = tester.widget<RichText>(line('1089000')).text.style!;
    expect(spans.single.style!.fontSize, lessThan(charged.fontSize!));
  });

  testWidgets('nothing is struck through without a discount', (tester) async {
    expect(await struckThrough(tester), isEmpty);
  });
}
