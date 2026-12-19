import 'game_store.dart';
import 'inventory.dart';
import 'progress.dart';
import 'settings.dart';

/// [GameStore] kept in memory, for tests.
final class MemoryGameStore implements GameStore {
  MemoryGameStore({
    this.savedProgress = const Progress(),
    this.savedInventory = const Inventory(),
    this.savedSettings = const Settings(),
  });

  Progress savedProgress;
  Inventory savedInventory;
  Settings savedSettings;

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
}
