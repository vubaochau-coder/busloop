import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import 'game_store.dart';
import 'hive_boxes.dart';
import 'inventory.dart';
import 'progress.dart';

/// [GameStore] in three Hive boxes (roadmap 3.3), one JSON string with a
/// `"v"` field per box under the key `data`. An unreadable value counts as
/// a new player.
final class HiveGameStore implements GameStore {
  HiveGameStore(this._settings, this._progress, this._inventory);

  static const key = 'data';

  /// Opens the boxes. Call after `Hive.initFlutter()`.
  static Future<HiveGameStore> open() async => HiveGameStore(
    await Hive.openBox<String>(HiveBoxes.settings),
    await Hive.openBox<String>(HiveBoxes.progress),
    await Hive.openBox<String>(HiveBoxes.inventory),
  );

  final Box<String> _settings;
  final Box<String> _progress;
  final Box<String> _inventory;

  @override
  Future<Progress> progress() async =>
      _read(_progress, Progress.fromJson) ?? const Progress();

  @override
  Future<void> saveProgress(Progress progress) =>
      _progress.put(key, jsonEncode(progress.toJson()));

  @override
  Future<Inventory> inventory() async =>
      _read(_inventory, Inventory.fromJson) ?? const Inventory();

  @override
  Future<void> saveInventory(Inventory inventory) =>
      _inventory.put(key, jsonEncode(inventory.toJson()));

  @override
  Future<int> speed() async =>
      _read(_settings, (json) {
        final speed = json['speed'];
        return json['v'] == 1 && (speed == 1 || speed == 2)
            ? speed! as int
            : null;
      }) ??
      1;

  @override
  Future<void> saveSpeed(int speed) =>
      _settings.put(key, jsonEncode({'v': 1, 'speed': speed}));

  static T? _read<T>(Box<String> box, T? Function(Map<String, Object?>) read) {
    final raw = box.get(key);
    if (raw == null) return null;
    try {
      return read(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }
}
