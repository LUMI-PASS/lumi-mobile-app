import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_pass/common/utils/new_coins_summary.dart';
import 'package:lumi_pass/data/api_model/class_full/class_full_model.dart';
import 'package:lumi_pass/data/api_model/new_coins/new_coin_enums.dart';
import 'package:lumi_pass/data/api_model/new_coins/new_coin_models.dart';
import 'package:lumi_pass/data/api_model/order/order_model.dart';
import 'package:lumi_pass/data/api_model/order/user_order.dart';

/// The "new coins" models are hand-parsed, and the backend they read from can
/// be older than the app, newer than it, or half-configured (it is live on
/// production before any pack exists). So what is tested here is mostly what
/// happens when a field is absent or a vocabulary grows.
void main() {
  group('enums fall back to unknown', () {
    test('pack kind', () {
      expect(NewCoinPackKind.fromKey('main'), NewCoinPackKind.main);
      expect(NewCoinPackKind.fromKey('extra'), NewCoinPackKind.extra);
      expect(NewCoinPackKind.fromKey('yearly'), NewCoinPackKind.unknown);
      expect(NewCoinPackKind.fromKey(null), NewCoinPackKind.unknown);
      // The fallback's own key must never match a real payload.
      expect(NewCoinPackKind.fromKey(''), NewCoinPackKind.unknown);
    });

    test('lot kind', () {
      for (final kind in NewCoinLotKind.values) {
        if (kind == NewCoinLotKind.unknown) continue;
        expect(NewCoinLotKind.fromKey(kind.key), kind);
      }
      expect(NewCoinLotKind.fromKey('gift'), NewCoinLotKind.unknown);
      expect(NewCoinLotKind.fromKey(null), NewCoinLotKind.unknown);
    });

    test('transaction kind', () {
      for (final kind in NewCoinTransactionKind.values) {
        if (kind == NewCoinTransactionKind.unknown) continue;
        expect(NewCoinTransactionKind.fromKey(kind.key), kind);
      }
      expect(
        NewCoinTransactionKind.fromKey('some_future_kind'),
        NewCoinTransactionKind.unknown,
      );
      expect(
          NewCoinTransactionKind.fromKey(null), NewCoinTransactionKind.unknown);
    });

    test('error code, read off a response body', () {
      expect(
        NewCoinErrorCode.fromResponse({'error_code': 'insufficient_new_coins'}),
        NewCoinErrorCode.insufficient,
      );
      expect(
        NewCoinErrorCode.fromResponse(
            {'error_code': 'new_coins_not_cancelable'}),
        NewCoinErrorCode.notCancelable,
      );
      expect(
        NewCoinErrorCode.fromResponse({'error_code': 'promo_max_order'}),
        NewCoinErrorCode.unknown,
      );
      // Not a map at all — a gateway HTML page, a bare string, nothing.
      expect(NewCoinErrorCode.fromResponse('Bad Gateway'),
          NewCoinErrorCode.unknown);
      expect(NewCoinErrorCode.fromResponse(null), NewCoinErrorCode.unknown);
      // `unknown` is not a coin refusal, so it carries no message of its own.
      expect(NewCoinErrorCode.unknown.messageKey, isNull);
    });
  });

  group('NewCoinCatalogue', () {
    test('parses the shelf', () {
      final c = NewCoinCatalogue.fromJson({
        'main': [
          {
            'id': 'p1',
            'kind': 'main',
            'name': 'Start',
            'description': null,
            'price': 450000,
            'coins': 100,
            'valid_days': 30,
            'price_per_coin': 4500,
            'currency': 'UZS',
          },
        ],
        'extra': [
          {
            'id': 'p2',
            'kind': 'extra',
            'name': 'Top-up',
            'description': 'Ten more',
            'price': 50000,
            'coins': 10,
            'valid_days': 7,
            'price_per_coin': 5000,
          },
        ],
        'activity_rate': 4500,
        'can_buy_extras': true,
        'first_pack_bonus': 5,
      });

      expect(c.isOnSale, isTrue);
      expect(c.main.single.kind, NewCoinPackKind.main);
      expect(c.main.single.coins, 100);
      expect(c.main.single.validDays, 30);
      expect(c.main.single.pricePerCoin, 4500);
      expect(c.main.single.description, isNull);
      expect(c.extra.single.kind, NewCoinPackKind.extra);
      expect(c.extra.single.description, 'Ten more');
      expect(c.activityRate, 4500);
      expect(c.canBuyExtras, isTrue);
      expect(c.firstPackBonus, 5);
    });

    test('an empty body is an empty shelf, not a crash', () {
      final c = NewCoinCatalogue.fromJson({});
      expect(c.isOnSale, isFalse);
      expect(c.main, isEmpty);
      expect(c.extra, isEmpty);
      expect(c.canBuyExtras, isFalse);
      expect(c.firstPackBonus, 0);
    });

    test('a discounted pack carries the regular price to strike through', () {
      final pack = NewCoinPack.fromJson(
          {'id': 'x', 'price': 143100, 'old_price': 159000});
      expect(pack.price, 143100);
      expect(pack.oldPrice, 159000);
    });

    test('no old price without a discount, or when it is not above the price',
        () {
      num? old(Object? v) =>
          NewCoinPack.fromJson({'price': 159000, 'old_price': v}).oldPrice;
      expect(NewCoinPack.fromJson({'price': 159000}).oldPrice, isNull);
      expect(old(null), isNull);
      expect(old(159000), isNull);
      expect(old(100000), isNull);
    });

    test('a pack of an unmodelled kind still parses', () {
      final pack = NewCoinPack.fromJson({'id': 'x', 'kind': 'yearly'});
      expect(pack.kind, NewCoinPackKind.unknown);
      expect(pack.kindKey, 'yearly');
      expect(pack.name, '');
      expect(pack.price, 0);
      expect(pack.pricePerCoin, isNull);
    });
  });

  group('NewCoinBalance', () {
    test('parses lots and the nearest deadline', () {
      final b = NewCoinBalance.fromJson({
        'balance': 42,
        'has_active_main': true,
        'nearest_expiry': '2026-11-01T00:00:00.000Z',
        'nearest_expiry_coins': 12,
        'lots': [
          {
            'id': 'l1',
            'kind': 'main',
            'coins_total': 100,
            'coins_left': 12,
            'expires_at': '2026-11-01T00:00:00.000Z',
            'purchased_at': '2026-10-02T00:00:00.000Z',
            'status': 'active',
          },
          {
            'id': 'l2',
            'kind': 'single',
            'coins_total': 30,
            'coins_left': 30,
            'expires_at': null,
            'purchased_at': '2026-10-03T00:00:00.000Z',
            'status': 'active',
          },
          {'id': 'l3', 'kind': 'cashback', 'coins_left': 0},
        ],
      });

      expect(b.balance, 42);
      expect(b.hasActiveMain, isTrue);
      expect(b.nearestExpiry, DateTime.utc(2026, 11, 1));
      expect(b.nearestExpiryCoins, 12);
      expect(b.lots, hasLength(3));
      expect(b.lots[0].kind, NewCoinLotKind.main);
      expect(b.lots[1].kind, NewCoinLotKind.single);
      // Loose coins never expire.
      expect(b.lots[1].expiresAt, isNull);
      expect(b.lots[2].kind, NewCoinLotKind.unknown);
      expect(b.lots[2].coinsTotal, 0);
    });

    test('absent fields read as an empty balance', () {
      final b = NewCoinBalance.fromJson({});
      expect(b.balance, 0);
      expect(b.hasActiveMain, isFalse);
      expect(b.nearestExpiry, isNull);
      expect(b.nearestExpiryCoins, 0);
      expect(b.lots, isEmpty);
    });
  });

  group('NewCoinTransactionPage', () {
    test('reads data + meta side by side (this endpoint is not wrapped)', () {
      final page = NewCoinTransactionPage.fromJson({
        'data': [
          {
            'id': 't1',
            'kind': 'spend',
            'amount': -14,
            'balance_after': 86,
            'order_id': 'o1',
            'activity_id': 'a1',
            'note': null,
            'created_at': '2026-10-03T10:00:00.000Z',
          },
          {'id': 't2', 'kind': 'cashback', 'amount': 3},
        ],
        'meta': {'page': 1, 'limit': 20, 'total': 45},
      });

      expect(page.items, hasLength(2));
      expect(page.items[0].kind, NewCoinTransactionKind.spend);
      expect(page.items[0].amount, -14);
      expect(page.items[0].balanceAfter, 86);
      expect(page.items[0].orderId, 'o1');
      expect(page.items[0].note, isNull);
      expect(page.items[1].kind, NewCoinTransactionKind.unknown);
      expect(page.items[1].createdAt, isNull);
      expect(page.total, 45);
      expect(page.hasMore, isTrue);
    });

    test('no meta means one page', () {
      final page = NewCoinTransactionPage.fromJson({'data': []});
      expect(page.items, isEmpty);
      expect(page.page, 1);
      expect(page.hasMore, isFalse);
    });
  });

  group('NewCoinPurchaseResult', () {
    test('carries the ordinary checkout result plus what the order mints', () {
      final r = NewCoinPurchaseResult.fromJson({
        'order_id': 'o9',
        'kind': 'main',
        'coins': 100,
        'valid_days': 30,
        'total_amount': 450000,
        'payable_amount': 450000,
        'currency': 'UZS',
        'status': 'pending',
        'payment_provider': 'click',
        'checkout_url': 'https://pay.example/x',
      });

      expect(r.coins, 100);
      expect(r.validDays, 30);
      expect(r.kind, NewCoinLotKind.main);
      expect(r.checkout.orderId, 'o9');
      expect(r.checkout.totalAmount, 450000);
      expect(r.checkout.checkoutUrl, 'https://pay.example/x');
      expect(r.checkout.isCardOtpPending, isFalse);
      // Buying coins is a money order, not a coin-paid one.
      expect(r.checkout.paidWithNewCoins, isFalse);
    });

    test('a card purchase comes back as a transaction to confirm', () {
      final r = NewCoinPurchaseResult.fromJson({
        'order_id': 'o9',
        'kind': 'single',
        'coins': 3,
        'checkout_url': null,
        'transaction_id': 'tx',
        'cid': 'c',
      });
      expect(r.kind, NewCoinLotKind.single);
      expect(r.validDays, 0);
      expect(r.checkout.isCardOtpPending, isTrue);
    });
  });

  group('NewCoinShortfall', () {
    test('reads an insufficient_new_coins refusal', () {
      final s = NewCoinShortfall.fromResponse({
        'message': 'Not enough coins for this booking',
        'error_code': 'insufficient_new_coins',
        'required': 14,
        'available': 9,
        'missing': 5,
      });
      expect(s, isNotNull);
      expect(s!.required, 14);
      expect(s.available, 9);
      expect(s.missing, 5);
    });

    test('works `missing` out when the server left it off', () {
      final s = NewCoinShortfall.fromResponse({
        'error_code': 'insufficient_new_coins',
        'required': 14,
        'available': 9,
      });
      expect(s!.missing, 5);
    });

    test('any other refusal is not a shortfall', () {
      expect(
        NewCoinShortfall.fromResponse({'error_code': 'new_coins_exclusive'}),
        isNull,
      );
      expect(NewCoinShortfall.fromResponse(null), isNull);
    });

    test('a local shortfall never goes negative', () {
      expect(NewCoinShortfall.of(required: 5, available: 9).missing, 0);
      expect(NewCoinShortfall.of(required: 9, available: 5).missing, 4);
    });
  });

  group('newCoinPriceFor (display fallback)', () {
    test('rounds up, like the server', () {
      expect(newCoinPriceFor(45000, 4500), 10);
      expect(newCoinPriceFor(45001, 4500), 11);
      expect(newCoinPriceFor(100, 4500), 1);
    });

    test('has nothing to say without a rate or a price', () {
      expect(newCoinPriceFor(45000, null), isNull);
      expect(newCoinPriceFor(45000, 0), isNull);
      expect(newCoinPriceFor(0, 4500), isNull);
    });
  });

  group('coin fields on existing models', () {
    test('a coin-paid checkout result', () {
      final r = CheckoutResult.fromJson({
        'order_id': 'o1',
        'total_amount': 60000,
        'payable_amount': 0,
        'status': 'paid',
        'checkout_url': null,
        'paid_with': 'new_coins',
        'new_coin_amount': 14,
        'new_coin_balance': 86,
      });
      expect(r.paidWithNewCoins, isTrue);
      expect(r.newCoinAmount, 14);
      expect(r.newCoinBalance, 86);
      expect(r.checkoutUrl, '');
      expect(r.status, 'paid');
    });

    test('a money checkout result, and one from a server without coins', () {
      final money = CheckoutResult.fromJson({
        'order_id': 'o1',
        'total_amount': 60000,
        'paid_with': 'money',
        'new_coin_amount': null,
        'new_coin_balance': null,
      });
      expect(money.paidWithNewCoins, isFalse);
      expect(money.newCoinAmount, 0);
      expect(money.newCoinBalance, isNull);

      final old = CheckoutResult.fromJson({'order_id': 'o1'});
      expect(old.paidWithNewCoins, isFalse);
      expect(old.newCoinAmount, 0);
    });

    test('an order paid with coins, and one that was not', () {
      final coins = UserOrder.fromJson({
        '_id': 'o1',
        'status': 'paid',
        'total_amount': 60000,
        'paid_with_new_coins': true,
        'new_coin_amount': 14,
      });
      expect(coins.paidWithNewCoins, isTrue);
      expect(coins.newCoinAmount, 14);

      final money = UserOrder.fromJson({'_id': 'o2', 'status': 'paid'});
      expect(money.paidWithNewCoins, isFalse);
      expect(money.newCoinAmount, 0);
    });

    test('an activity with coin prices', () {
      final c = ClassFullModel.fromJson({
        '_id': 'a1',
        'price_min': 30000,
        'price_max': 60000,
        'new_coin_rate': 4500,
        'new_coin_price_min': 7,
        'new_coin_price_max': 14,
        'age_tiers': [
          {
            'age_from': 3,
            'age_to': 6,
            'durations': [
              {'duration': 60, 'price': 30000, 'new_coin_price': 7},
              // A row the server did not price in coins.
              {'duration': 120, 'price': 60000},
            ],
          },
        ],
      });
      expect(c.hasNewCoinPrices, isTrue);
      expect(c.newCoinPriceMin, 7);
      expect(c.newCoinPriceMax, 14);
      expect(c.ageTiers.single.durations[0].newCoinPrice, 7);
      expect(c.ageTiers.single.durations[1].newCoinPrice, isNull);
      // The flat summary derived from the tiers keeps the cheapest row's coins.
      expect(c.pricesSummary.single.newCoinPrice, 7);
    });

    test('legacy flat prices carry their coin price', () {
      final c = ClassFullModel.fromJson({
        'new_coin_rate': 4500,
        'prices_summary': [
          {'age_from': 3, 'age_to': 6, 'price': 45000, 'new_coin_price': 10},
        ],
      });
      expect(c.pricesSummary.single.newCoinPrice, 10);
    });

    test('old data has no coin prices at all', () {
      final c = ClassFullModel.fromJson({
        'prices_summary': [
          {'age_from': 3, 'age_to': 6, 'price': 45000},
        ],
      });
      expect(c.hasNewCoinPrices, isFalse);
      expect(c.newCoinRate, isNull);
      expect(c.newCoinPriceMin, isNull);
      expect(c.pricesSummary.single.newCoinPrice, isNull);
    });

    test('a course is never quoted in coins, whatever the payload says', () {
      final c = ClassFullModel.fromJson({
        'is_course': true,
        'new_coin_rate': 4500,
        'new_coin_price_min': 7,
      });
      expect(c.hasNewCoinPrices, isFalse);
    });
  });

  group('NewCoinCatalogue.topUpPacks', () {
    Map<String, dynamic> pack(String id, String kind, int coins, int price) =>
        {'id': id, 'kind': kind, 'coins': coins, 'price': price};

    NewCoinCatalogue shelf({required bool liveMain}) =>
        NewCoinCatalogue.fromJson({
          'main': [
            pack('m40', 'main', 40, 159000),
            pack('m90', 'main', 90, 349000),
            pack('m150', 'main', 150, 579000),
          ],
          'extra': [
            pack('e20', 'extra', 20, 85000),
            pack('e10', 'extra', 10, 45000),
            pack('e15', 'extra', 15, 65000),
          ],
          'can_buy_extras': liveMain,
        });

    List<String> ids(List<NewCoinPack> packs) =>
        packs.map((p) => p.id).toList();

    test('a live main pack is topped up with extras only, big enough ones', () {
      // 13 short: never the exact 13 — the 15 pack and up, cheapest first.
      expect(ids(shelf(liveMain: true).topUpPacks(13)), ['e15', 'e20']);
    });

    test('no live main pack (never bought, or expired): main packs only', () {
      expect(
        ids(shelf(liveMain: false).topUpPacks(13)),
        ['m40', 'm90', 'm150'],
      );
      expect(ids(shelf(liveMain: false).topUpPacks(41)), ['m90', 'm150']);
    });

    test('a pack holding exactly the gap counts as big enough', () {
      expect(ids(shelf(liveMain: true).topUpPacks(15)), ['e15', 'e20']);
    });

    test('a live main pack falls back to main packs when no extra fits', () {
      expect(ids(shelf(liveMain: true).topUpPacks(21)), ['m40', 'm90', 'm150']);
      expect(ids(shelf(liveMain: true).topUpPacks(91)), ['m150']);
    });

    test('nothing big enough is an empty shelf, not a smaller pack', () {
      expect(shelf(liveMain: true).topUpPacks(151), isEmpty);
      expect(shelf(liveMain: false).topUpPacks(151), isEmpty);
    });
  });

  group('NewCoinsSummary', () {
    test('a gift with a deadline is over the moment it passes', () {
      NewCoinsSummary ending(Duration fromNow) =>
          const NewCoinsSummary().withCatalogue(NewCoinCatalogue.fromJson({
            'main': [
              {'id': 'm', 'kind': 'main', 'price': 159000, 'coins': 40},
            ],
            'first_pack_bonus': 10,
            'first_pack_bonus_ends_at':
                DateTime.now().add(fromNow).toUtc().toIso8601String(),
          }));
      final running = ending(const Duration(hours: 1));
      expect(running.hasFirstPackGift, isTrue);
      expect(running.firstPackBonusEndsAt!.isUtc, isFalse);
      expect(running.withBalance(NewCoinBalance.empty).firstPackBonusEndsAt,
          running.firstPackBonusEndsAt);
      expect(ending(const Duration(seconds: -1)).hasFirstPackGift, isFalse);

      final ended = running.withoutFirstPackGift();
      expect(ended.hasFirstPackGift, isFalse);
      expect(ended.firstPackBonusEndsAt, isNull);
      expect(ended.onSale, isTrue);
    });

    test('no deadline from the server means none in the app', () {
      final c = NewCoinCatalogue.fromJson(
          {'first_pack_bonus': 10, 'first_pack_bonus_ends_at': null});
      expect(c.firstPackBonusEndsAt, isNull);
      expect(NewCoinCatalogue.fromJson({'first_pack_bonus': 10})
          .firstPackBonusEndsAt, isNull);
    });

    test('the first-pack gift is advertised only with a pack to buy', () {
      NewCoinsSummary of(Map<String, dynamic> json) => const NewCoinsSummary()
          .withCatalogue(NewCoinCatalogue.fromJson(json));
      final main = [
        {'id': 'm', 'kind': 'main', 'price': 159000, 'coins': 40},
      ];
      final offered = of({'main': main, 'first_pack_bonus': 10});
      expect(offered.hasFirstPackGift, isTrue);
      expect(offered.firstPackBonus, 10);
      // Survives a balance refresh; gone once the server stops offering it.
      expect(
        offered.withBalance(NewCoinBalance.empty).hasFirstPackGift,
        isTrue,
      );
      expect(of({'main': main, 'first_pack_bonus': 0}).hasFirstPackGift,
          isFalse);
      expect(of({'first_pack_bonus': 10}).hasFirstPackGift, isFalse);
      expect(offered == of({'main': main}), isFalse);
    });

    test('invisible until a main pack is on sale', () {
      expect(const NewCoinsSummary().isVisible, isFalse);
      final extrasOnly = const NewCoinsSummary().withCatalogue(
        NewCoinCatalogue.fromJson({
          'extra': [
            {'id': 'p', 'kind': 'extra'},
          ],
        }),
      );
      expect(extrasOnly.isVisible, isFalse);

      final onSale = const NewCoinsSummary().withCatalogue(
        NewCoinCatalogue.fromJson({
          'main': [
            {'id': 'p', 'kind': 'main'},
          ],
        }),
      );
      expect(onSale.isVisible, isTrue);
    });

    test('coins already held stay visible after the shelf empties', () {
      final held = const NewCoinsSummary()
          .withBalance(NewCoinBalance.fromJson({'balance': 3}));
      expect(held.onSale, isFalse);
      expect(held.isVisible, isTrue);
    });

    test('signing out keeps the shelf and drops the coins', () {
      final signedIn = const NewCoinsSummary()
          .withCatalogue(NewCoinCatalogue.fromJson({
            'main': [
              {'id': 'p', 'kind': 'main'},
            ],
            'can_buy_extras': true,
            'activity_rate': 4500,
          }))
          .withBalance(NewCoinBalance.fromJson({
            'balance': 20,
            'has_active_main': true,
          }));
      final out = signedIn.signedOut();
      expect(out.onSale, isTrue);
      expect(out.activityRate, 4500);
      expect(out.balance, 0);
      expect(out.hasActiveMain, isFalse);
      expect(out.canBuyExtras, isFalse);
    });
  });

  // These keys are built from enums (`kind.labelKey`, `code.messageKey`), so a
  // grep for `'key'.tr()` misses them and a missing row would only be found by
  // a parent reading the raw key on screen.
  group('translations', () {
    late Map<String, List<String>> translations;

    setUpAll(() {
      final raw =
          File('assets/localization/translations.csv').readAsStringSync();
      final rows =
          const CsvToListConverter(eol: '\n', shouldParseNumbers: false)
              .convert(raw);
      translations = {
        for (final row in rows)
          if (row.isNotEmpty)
            row.first.toString(): row.skip(1).map((c) => c.toString()).toList(),
      };
    });

    test('every enum-built key has ru, uz and en', () {
      final keys = <String>[
        for (final k in NewCoinLotKind.values) k.labelKey,
        for (final k in NewCoinTransactionKind.values) k.labelKey,
        for (final c in NewCoinErrorCode.values)
          if (c.messageKey != null) c.messageKey!,
      ];
      final problems = <String>[];
      for (final key in keys) {
        final row = translations[key];
        if (row == null || row.length < 3) {
          problems.add('$key — missing or short');
          continue;
        }
        if (row.take(3).any((c) => c.trim().isEmpty)) {
          problems.add('$key — blank column');
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });

  group('history row names what it was for', () {
    test('an activity spend reads its activity, branch and lesson', () {
      final tx = NewCoinTransaction.fromJson({
        'id': 't1',
        'kind': 'spend',
        'amount': -5,
        'balance_after': 35,
        'refunded': true,
        'order_id': 'o1',
        'order_type': 'activity',
        'activity_name': {'uz': 'Suzish', 'ru': 'Плавание', 'en': 'Swimming'},
        'branch_name': 'Aqua Kids',
        'ticket_date': '2026-11-18',
        'start_time': '16:30',
        'tickets': 2,
      });
      expect(tx.orderType, NewCoinOrderType.activity);
      expect(tx.refunded, isTrue);
      expect(tx.activityName, isNotNull);
      expect(tx.branchName, 'Aqua Kids');
      expect(tx.lessonAt, DateTime(2026, 11, 18, 16, 30));
      expect(tx.tickets, 2);
    });

    test('a shop spend reads its shop order and item', () {
      final tx = NewCoinTransaction.fromJson({
        'id': 't2',
        'kind': 'spend',
        'amount': -7,
        'balance_after': 28,
        'order_type': 'shop',
        'shop_order_id': 's1',
        'item_name': {'ru': 'Футболка'},
        'item_count': 3,
      });
      expect(tx.orderType, NewCoinOrderType.shop);
      expect(tx.shopOrderId, 's1');
      expect(tx.itemName, 'Футболка');
      expect(tx.itemCount, 3);
    });

    test('an older server sends none of it, and the row stays bare', () {
      final tx = NewCoinTransaction.fromJson({
        'id': 't3',
        'kind': 'spend',
        'amount': -5,
        'balance_after': 35,
        'order_type': 'something_new',
      });
      expect(tx.orderType, NewCoinOrderType.unknown);
      expect(tx.activityName, isNull);
      expect(tx.packName, isNull);
      expect(tx.lessonAt, isNull);
      expect(tx.refunded, isFalse);
    });
  });
}
