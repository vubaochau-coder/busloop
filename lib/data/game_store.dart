import 'inventory.dart';
import 'progress.dart';
import 'settings.dart';

/// Saved progress, inventory and settings. Hive in the app, memory in tests.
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
}
