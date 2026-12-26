import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/data/api_model/new_coins/new_coin_models.dart';

/// "What are 40 coins enough for?" on a tariff's card.
void main() {
  test('every pack gets its own numbers, rounded down', () {
    const reach = NewCoinReach(branches: 40, sportCoins: 10, playCoins: 12);
    expect(reach.visitsFor(40), (sport: 4, play: 3));
    expect(reach.visitsFor(90), (sport: 9, play: 7));
    expect(reach.visitsFor(150), (sport: 15, play: 12));
    expect(reach.visitsFor(290), (sport: 29, play: 24));
  });

  test('no claim when the numbers are missing or too small', () {
    expect(const NewCoinReach().visitsFor(40), isNull);
    expect(const NewCoinReach(sportCoins: 10).visitsFor(40), isNull);
    expect(
      const NewCoinReach(sportCoins: 10, playCoins: 12).visitsFor(10),
      isNull,
    );
  });

  test('a server that does not send it yet, or sends null, is fine', () {
    for (final json in [
      <String, dynamic>{},
      <String, dynamic>{'reach': null},
      <String, dynamic>{
        'reach': {'branches': 40, 'sport_coins': null, 'play_coins': null},
      },
    ]) {
      expect(NewCoinCatalogue.fromJson(json).reach.visitsFor(40), isNull);
    }
    final full = NewCoinCatalogue.fromJson({
      'reach': {'branches': 40, 'sport_coins': 10, 'play_coins': 12},
    }).reach;
    expect(full.branches, 40);
    expect(full.visitsFor(40), (sport: 4, play: 3));
  });

  test('every text of the card exists in all three languages', () {
    final rows = File('assets/localization/translations.csv').readAsLinesSync();
    for (final key in [
      'new_coins_enough_for',
      'new_coins_worth',
      'new_coins_feat_choose_title',
      'new_coins_feat_choose_body',
      'new_coins_feat_choose_body_plain',
      'new_coins_feat_kids_title',
      'new_coins_feat_kids_body',
      'new_coins_feat_carry_title',
      'new_coins_feat_carry_body_days',
    ]) {
      expect(rows.where((r) => r.startsWith('$key,')), hasLength(1),
          reason: key);
    }
  });
}
