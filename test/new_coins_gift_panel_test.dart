import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/common/styles/app_color_scheme.dart';
import 'package:lumi_pass/common/widget/gift_countdown_text.dart';
import 'package:lumi_pass/data/api_model/new_coins/new_coin_models.dart';
import 'package:lumi_pass/presentation/app/new_coins/widgets/new_coins_widgets.dart';

/// The first-pack gift on a pack's page, on the narrowest phone we support.
void main() {
  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          theme: ThemeData(extensions: const [AppColorScheme.light]),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  Widget card({int gift = 0, DateTime? endsAt}) => NewCoinPackFeatures(
        tone: NewCoinTone.main(0),
        title: 'In the pack',
        subtitle: 'About it',
        features: const [
          NewCoinFeature(icon: Icons.toll_rounded, title: 'Coins'),
        ],
        giftCoins: gift,
        giftEndsAt: endsAt,
      );

  final gift = find.byIcon(Icons.card_giftcard_rounded);

  testWidgets('the gift leads the card, with the time left', (tester) async {
    await pump(
      tester,
      card(gift: 10, endsAt: DateTime.now().add(const Duration(hours: 20))),
    );
    expect(gift, findsOneWidget);
    expect(find.byType(GiftCountdownPill), findsOneWidget);
    expect(
      tester.getBottomLeft(gift).dy,
      lessThan(tester.getTopLeft(find.text('In the pack')).dy),
    );
  });

  testWidgets('a gift without a deadline gets no timer', (tester) async {
    await pump(tester, card(gift: 10));
    expect(gift, findsOneWidget);
    expect(find.byType(GiftCountdownPill), findsNothing);
  });

  testWidgets('no gift, no panel', (tester) async {
    await pump(tester, card());
    expect(gift, findsNothing);
  });

  testWidgets('"+10" stands beside the coin count only with a gift',
      (tester) async {
    Widget header(int coins) => NewCoinPackHeader(
          pack: const NewCoinPack(
            id: 'p1',
            kindKey: 'main',
            name: 'Max',
            price: 1089000,
            coins: 290,
            validDays: 30,
          ),
          tone: NewCoinTone.main(3),
          giftCoins: coins,
        );
    await pump(tester, header(10));
    expect(find.text('+10'), findsOneWidget);
    await pump(tester, header(0));
    expect(find.text('+10'), findsNothing);
  });

  testWidgets('the dots sit below the fade, on solid ground', (tester) async {
    await pump(
      tester,
      NewCoinsBuyBar(
        tone: NewCoinTone.main(0),
        isLoading: false,
        onBuy: () {},
        dots: const NewCoinsDots(count: 4, active: 0),
      ),
    );
    final fade = find.byWidgetPredicate(
      (w) =>
          w is Container &&
          w.child == null &&
          w.decoration is BoxDecoration &&
          (w.decoration! as BoxDecoration).gradient != null,
    );
    expect(
      tester.getTopLeft(find.byType(NewCoinsDots)).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(fade.first).dy),
    );
  });
}
