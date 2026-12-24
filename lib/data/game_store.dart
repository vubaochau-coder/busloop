import 'daily_reward.dart';
import 'inventory.dart';
import 'premium.dart';
import 'progress.dart';
import 'settings.dart';
import 'weekly_deals.dart';

/// Saved progress, inventory, settings, purchases, daily rewards and
/// weekly deals. Hive in the app, memory in tests.
abstract interface class GameStore {
  /// Saved progress, or a new player's.
  Future<Progress> progress();

  Future<void> saveProgress(Progress progress);

  /// Saved inventory, or a new player's.
  Future<Inventory> inventory();

  Future<void> saveInventory(Inventory inventory);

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
