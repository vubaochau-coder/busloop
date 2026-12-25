import 'dart:io';

import 'package:busloop/data/daily_reward.dart';
import 'package:busloop/data/hive_boxes.dart';
import 'package:busloop/data/hive_game_store.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/premium.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/data/settings.dart';
import 'package:busloop/data/unfinished_level.dart';
import 'package:busloop/data/weekly_deals.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../engine/lot_test_helpers.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('busloop_hive');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  test('a new player gets defaults', () async {
    final store = await HiveGameStore.open();
    expect(await store.progress(), const Progress());
    expect(await store.inventory(), const Inventory());
    expect(await store.settings(), const Settings());
    expect(await store.premium(), const Premium());
    expect(await store.dailyReward(), const DailyReward());
    expect(await store.weeklyDeals(), const WeeklyDeals());
  });

  test('saved values come back after reopening the boxes', () async {
    final store = await HiveGameStore.open();
    await store.saveProgress(const Progress(levelNumber: 12, levelsWon: 11));
    const inventory = Inventory(
      coins: 70,
      boosters: {BoosterKind.recolor: 3},
      gifted: {BoosterKind.crane, BoosterKind.recolor},
      received: {'booster_pack': 2},
    );
    await store.saveInventory(inventory);
    await store.saveSettings(const Settings(sound: false));
    await store.savePremium(const Premium(adsRemoved: true));
    await store.saveDailyReward(const DailyReward(lastDay: 20809, claims: 3));
    await store.saveWeeklyDeals(const WeeklyDeals(boughtWeek: 2973));
    await Hive.close();
    final again = await HiveGameStore.open();
    expect((await again.progress()).levelNumber, 12);
    expect(await again.inventory(), inventory);
    expect((await again.premium()).adsRemoved, isTrue);
    expect(await again.settings(), const Settings(sound: false));
    expect(
      await again.dailyReward(),
      const DailyReward(lastDay: 20809, claims: 3),
    );
    expect(await again.weeklyDeals(), const WeeklyDeals(boughtWeek: 2973));
  });

  test('an unreadable value counts as a new player', () async {
    final box = await Hive.openBox<String>(HiveBoxes.progress);
    await box.put(HiveGameStore.key, 'not json');
    final store = await HiveGameStore.open();
    expect(await store.progress(), const Progress());
  });
  test('settings saved before sound existed keep sound on', () async {
    final box = await Hive.openBox<String>(HiveBoxes.settings);
    await box.put(HiveGameStore.key, '{"v":1,"speed":2}');
    final store = await HiveGameStore.open();
    expect(await store.settings(), const Settings());
  });

  test('unfinished levels come back, each under its number', () async {
    final level = sampleLevel();
    UnfinishedLevel left(int levelNumber) => UnfinishedLevel(
      levelNumber: levelNumber,
      level: level,
      board: Board.fromLevel(level)..tapBus(1),
      adReviveUsed: true,
      taps: 1,
      seconds: 9,
    );
    final store = await HiveGameStore.open();
    expect(await store.unfinishedLevel(12), isNull);
    await store.saveUnfinishedLevel(left(12));
    await store.saveUnfinishedLevel(left(1020811));
    await Hive.close();
    final again = await HiveGameStore.open();
    expect((await again.unfinishedLevel(12))!.toJson(), left(12).toJson());
    await again.dropUnfinishedLevels((levelNumber) => levelNumber == 12);
    expect(await again.unfinishedLevel(12), isNull);
    expect(await again.unfinishedLevel(1020811), isNotNull);
  });

  test('an unfinished level that cannot be read starts afresh', () async {
    final box = await Hive.openBox<String>(HiveBoxes.unfinished);
    await box.put('1', 'not json');
    await box.put('2', '{"v":2}');
    await box.put('3', '{"v":1,"levelNumber":3}');
    final store = await HiveGameStore.open();
    for (final levelNumber in [1, 2, 3]) {
      expect(await store.unfinishedLevel(levelNumber), isNull);
    }
  });
}
