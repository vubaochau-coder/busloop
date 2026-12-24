import 'daily_reward.dart';
import 'game_store.dart';
import 'inventory.dart';
import 'premium.dart';
import 'progress.dart';
import 'settings.dart';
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

  @override
  Future<Progress> progress() async => savedProgress;

  @override
  Future<void> saveProgress(Progress progress) async =>
      savedProgress = progress;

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
