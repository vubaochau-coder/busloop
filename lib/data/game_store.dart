import 'inventory.dart';
import 'progress.dart';

/// Saved progress, inventory and speed. Hive in the app, memory in tests.
abstract interface class GameStore {
  /// Saved progress, or a new player's.
  Future<Progress> progress();

  Future<void> saveProgress(Progress progress);

  /// Saved inventory, or a new player's.
  Future<Inventory> inventory();

  Future<void> saveInventory(Inventory inventory);

  /// The speed last chosen: 1 or 2.
  Future<int> speed();

  Future<void> saveSpeed(int speed);
}
