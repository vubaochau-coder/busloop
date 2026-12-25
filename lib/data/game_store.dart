import 'daily_reward.dart';
import 'inventory_store.dart';
import 'premium.dart';
import 'progress.dart';
import 'settings.dart';
import 'unfinished_level.dart';
import 'weekly_deals.dart';

/// Saved progress, unfinished levels, inventory, settings, purchases, daily
/// rewards and weekly deals. Hive in the app, memory in tests.
abstract interface class GameStore implements InventoryStore {
  /// Saved progress, or a new player's.
  Future<Progress> progress();

  Future<void> saveProgress(Progress progress);

  /// The level [levelNumber] as it was left before its end, or null.
  Future<UnfinishedLevel?> unfinishedLevel(int levelNumber);

  /// Keeps [unfinished] over what was saved of the same level.
  Future<void> saveUnfinishedLevel(UnfinishedLevel unfinished);

  /// Forgets the unfinished levels whose number is [which].
  Future<void> dropUnfinishedLevels(bool Function(int levelNumber) which);

  /// Saved settings, or the defaults.
  Future<Settings> settings();

  Future<void> saveSettings(Settings settings);

  /// Saved purchases, or none.
  Future<Premium> premium();

  Future<void> savePremium(Premium premium);

  /// Saved daily rewards, or none claimed.
  Future<DailyReward> dailyReward();

  Future<void> saveDailyReward(DailyReward dailyReward);

  /// Saved weekly deals of the coin shop, or none bought.
  Future<WeeklyDeals> weeklyDeals();

  Future<void> saveWeeklyDeals(WeeklyDeals weeklyDeals);
}
