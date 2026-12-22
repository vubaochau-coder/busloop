import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../data/hive_boxes.dart';
import 'update_snooze.dart';
import 'update_snooze_store.dart';

/// [UpdateSnoozeStore] in its own Hive box, one JSON string under `data`
/// like the other boxes; unreadable counts as no snooze.
final class HiveUpdateSnoozeStore implements UpdateSnoozeStore {
  HiveUpdateSnoozeStore(this._box);

  static const key = 'data';

  /// Opens the box. Call after `Hive.initFlutter()`.
  static Future<HiveUpdateSnoozeStore> open() async =>
      HiveUpdateSnoozeStore(await Hive.openBox<String>(HiveBoxes.update));

  final Box<String> _box;

  @override
  Future<UpdateSnooze?> load() async {
    final raw = _box.get(key);
    if (raw == null) return null;
    try {
      return UpdateSnooze.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> save(UpdateSnooze snooze) =>
      _box.put(key, jsonEncode(snooze.toJson()));
}
