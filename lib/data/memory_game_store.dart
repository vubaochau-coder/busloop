import 'game_store.dart';
import 'inventory.dart';
import 'progress.dart';

/// [GameStore] kept in memory, for tests.
final class MemoryGameStore implements GameStore {
  MemoryGameStore({
    this.savedProgress = const Progress(),
    this.savedInventory = const Inventory(),
    this.savedSpeed = 1,
  });

  Progress savedProgress;
  Inventory savedInventory;
  int savedSpeed;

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
  Future<int> speed() async => savedSpeed;

  @override
  Future<void> saveSpeed(int speed) async => savedSpeed = speed;
}
