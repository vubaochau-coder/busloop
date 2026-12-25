import 'dart:convert';

import 'daily_reward.dart';
import 'game_store.dart';
import 'inventory.dart';
import 'premium.dart';
import 'progress.dart';
import 'settings.dart';
import 'unfinished_level.dart';
import 'weekly_deals.dart';

/// [GameStore] kept in memory, for tests.
final class MemoryGameStore implements GameStore {
  MemoryGameStore({
    this.savedProgress = const Progress(),
    this.savedInventory = const Inventory(),
    this.savedSettings = const Settings(),
    this.savedPremium = const Premium(),
    this.savedDailyReward = const DailyReward(),
    this.savedWeeklyDeals = const WeeklyDeals(),
  });

  Progress savedProgress;
  Inventory savedInventory;
  Settings savedSettings;
  Premium savedPremium;
  DailyReward savedDailyReward;
  WeeklyDeals savedWeeklyDeals;

  /// Unfinished levels as JSON, by level number: a board goes on changing
  /// after it is saved.
  final Map<int, String> savedUnfinished = {};

  @override
  Future<Progress> progress() async => savedProgress;

  @override
  Future<void> saveProgress(Progress progress) async =>
      savedProgress = progress;

  @override
  Future<UnfinishedLevel?> unfinishedLevel(int levelNumber) async {
    final json = savedUnfinished[levelNumber];
    if (json == null) return null;
    return UnfinishedLevel.fromJson(jsonDecode(json) as Map<String, Object?>);
  }

  @override
  Future<void> saveUnfinishedLevel(UnfinishedLevel unfinished) async =>
      savedUnfinished[unfinished.levelNumber] = jsonEncode(unfinished.toJson());

  @override
  Future<void> dropUnfinishedLevels(
    bool Function(int levelNumber) which,
  ) async =>
      savedUnfinished.removeWhere((levelNumber, _) => which(levelNumber));

  @override
  Future<Inventory> inventory() async => savedInventory;

  @override
  Future<void> saveInventory(Inventory inventory) async =>
      savedInventory = inventory;

  @override
  Future<Settings> settings() async => savedSettings;

  @override
  Future<void> saveSettings(Settings settings) async =>
      savedSettings = settings;

  @override
  Future<Premium> premium() async => savedPremium;

  @override
  Future<void> savePremium(Premium premium) async => savedPremium = premium;

  @override
  Future<DailyReward> dailyReward() async => savedDailyReward;

  @override
  Future<void> saveDailyReward(DailyReward dailyReward) async =>
      savedDailyReward = dailyReward;

  @override
  Future<WeeklyDeals> weeklyDeals() async => savedWeeklyDeals;

  @override
  Future<void> saveWeeklyDeals(WeeklyDeals weeklyDeals) async =>
      savedWeeklyDeals = weeklyDeals;
}
