import 'dart:io';

import 'package:csv/csv.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/common/gen/strings.dart';
import 'package:lumi_pass/common/utils/fixed_csv_asset_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The language switch, end to end on the real CSV and the real locale list.
///
/// Changing the language is the one setting a parent who reads no Uzbek has to
/// get through before the app is usable at all, so the wiring behind it —
/// loader, supported locales, persistence — is worth a test of its own rather
/// than a manual tap through Profile every release.
Future<void> _pumpApp(
  WidgetTester tester, {
  required void Function(BuildContext) capture,
}) async {
  final app = EasyLocalization(
    supportedLocales: Strings.supportedLocales,
    path: 'assets/localization/translations.csv',
    assetLoader: FixedCsvAssetLoader(),
    startLocale: const Locale('uz', 'UZ'),
    fallbackLocale: const Locale('uz', 'UZ'),
    child: Builder(builder: (c) {
      return MaterialApp(
        localizationsDelegates: c.localizationDelegates,
        supportedLocales: c.supportedLocales,
        locale: c.locale,
        home: Builder(builder: (inner) {
          capture(inner);
          return Text('skip'.tr());
        }),
      );
    }),
  );

  // `runAsync`: the CSV comes off the real asset bundle, which the fake clock
  // a widget test runs on would otherwise leave hanging forever.
  await tester.runAsync(() async {
    await tester.pumpWidget(app);
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
  await tester.pump();
}

String _shown() => find
    .byType(Text)
    .evaluate()
    .map((e) => (e.widget as Text).data)
    .join('|');

void main() {
  testWidgets('every supported language can be switched to', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() => EasyLocalization.ensureInitialized());

    late BuildContext context;
    await _pumpApp(tester, capture: (c) => context = c);

    expect(_shown(), 'O‘tkazish', reason: 'starts in Uzbek');

    Future<void> switchTo(Locale locale) async {
      await tester.runAsync(() async {
        await context.setLocale(locale);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      await tester.pump();
    }

    await switchTo(const Locale('ru', 'RU'));
    expect(_shown(), 'Пропустить');

    await switchTo(const Locale('en', 'EN'));
    expect(_shown(), 'Skip');

    await switchTo(const Locale('uz', 'UZ'));
    expect(_shown(), 'O‘tkazish');
  }, timeout: const Timeout(Duration(seconds: 90)));

  testWidgets('the chosen language survives the next launch', (tester) async {
    // What easy_localization wrote last time the user pressed "Сохранить".
    SharedPreferences.setMockInitialValues({'locale': 'ru_RU'});
    await tester.runAsync(() => EasyLocalization.ensureInitialized());

    await _pumpApp(tester, capture: (_) {});

    // Russian, not the `startLocale` the two entry points in `main.dart` pass.
    expect(_shown(), 'Пропустить');
  }, timeout: const Timeout(Duration(seconds: 90)));

  test('the documents screen has its strings in all three languages', () {
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false)
        .convert(File('assets/localization/translations.csv').readAsStringSync());
    final byKey = {
      for (final row in rows)
        if (row.isNotEmpty)
          row.first.toString(): row.skip(1).map((c) => c.toString()).toList(),
    };
    // str,ru_RU,uz_UZ,en_EN — a changed header invalidates the rest of this.
    expect(byKey['str'], ['ru_RU', 'uz_UZ', 'en_EN']);

    const keys = [
      'documents_title',
      'documents_subtitle',
      'document_public_offer',
      'document_privacy_policy',
      'document_open_hint',
      'document_open_failed',
    ];
    for (final key in keys) {
      expect(byKey[key], isNotNull, reason: '$key is missing from the CSV');
      for (var i = 0; i < 3; i++) {
        expect(byKey[key]![i].trim(), isNotEmpty,
            reason: '$key has no ${byKey['str']![i]} translation');
      }
    }
  });
}
