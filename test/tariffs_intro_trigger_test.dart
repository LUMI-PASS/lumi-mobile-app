import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumi_pass/data/service/tariffs_intro_trigger.dart';
import 'package:lumi_pass/data/storage/storage.dart';

/// When the full-screen tariffs fall due: a detail page explored AND a search
/// or a filter — in either order, once per account, and never on sign-in.
void main() {
  late Directory tmp;
  late Box box;
  late Storage storage;
  late TariffsIntroTrigger trigger;

  /// Bumps of [tariffsIntroDue] since this test started.
  int due = 0;
  void onDue() => due++;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('lumi_tariffs_intro_test');
    Hive.init(tmp.path);
    box = await Hive.openBox('storage');
    storage = Storage(box);
    trigger = TariffsIntroTrigger(storage);
    due = 0;
    tariffsIntroDue.addListener(onDue);
  });

  tearDown(() async {
    tariffsIntroDue.removeListener(onDue);
    await Hive.deleteFromDisk();
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  test('one half alone owes nothing', () async {
    await trigger.detailPageExplored();
    expect(storage.tariffsIntroOwed(), isNull);
    expect(due, 0);

    await trigger.searchedOrFiltered();
    expect(storage.tariffsIntroOwed(), isTrue);
    expect(due, 1);
  });

  test('the other order counts the same', () async {
    await trigger.searchedOrFiltered();
    expect(storage.tariffsIntroOwed(), isNull);
    expect(due, 0);

    await trigger.detailPageExplored();
    expect(storage.tariffsIntroOwed(), isTrue);
    expect(due, 1);
  });

  test('the same half twice is still one half', () async {
    await trigger.detailPageExplored();
    await trigger.detailPageExplored();
    await trigger.detailPageExplored();
    expect(storage.tariffsIntroOwed(), isNull);
    expect(due, 0);
  });

  test('a standing debt is not bumped again by more browsing', () async {
    await trigger.detailPageExplored();
    await trigger.searchedOrFiltered();
    expect(due, 1);

    // Still owed — nothing has shown them yet.
    await trigger.searchedOrFiltered();
    await trigger.detailPageExplored();
    expect(due, 1);
    expect(storage.tariffsIntroOwed(), isTrue);
  });

  test('shown once, never owed again', () async {
    await trigger.detailPageExplored();
    await trigger.searchedOrFiltered();

    // What showTariffsIntroIfDue does as it puts them on screen.
    await storage.tariffsIntroShown.set(true);
    await storage.tariffsIntroOwed.set(null);

    await trigger.detailPageExplored();
    await trigger.searchedOrFiltered();
    expect(storage.tariffsIntroOwed(), isNull);
    expect(due, 1);
  });

  test('a sign-out leaves nothing behind for the next account', () async {
    await trigger.detailPageExplored();
    await trigger.searchedOrFiltered();
    await storage.tariffsIntroShown.set(true);
    await storage.tariffsIntroOwed.set(null);

    await storage.logout();

    expect(storage.tariffsIntroShown(), isNull);
    expect(storage.tariffsIntroDetailSeen(), isNull);
    expect(storage.tariffsIntroSearchSeen(), isNull);

    // The next account earns them from scratch.
    await trigger.detailPageExplored();
    expect(storage.tariffsIntroOwed(), isNull);
    await trigger.searchedOrFiltered();
    expect(storage.tariffsIntroOwed(), isTrue);
  });
}
