import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import 'daily_reward.dart';
import 'game_store.dart';
import 'hive_boxes.dart';
import 'inventory.dart';
import 'premium.dart';
import 'progress.dart';
import 'settings.dart';
import 'unfinished_level.dart';
import 'weekly_deals.dart';

/// [GameStore] in seven Hive boxes (roadmap 3.3), one JSON string with a
/// `"v"` field per box under the key `data` (unfinished levels: one per
/// level number). An unreadable value counts as a new player, or a level
/// not started.
final class HiveGameStore implements GameStore {
  HiveGameStore(
    this._settings,
    this._progress,
    this._inventory,
    this._premium,
    this._daily,
    this._shop,
    this._unfinished,
  );

  static const key = 'data';

  /// Opens the boxes. Call after `Hive.initFlutter()`.
  static Future<HiveGameStore> open() async => HiveGameStore(
    await Hive.openBox<String>(HiveBoxes.settings),
    await Hive.openBox<String>(HiveBoxes.progress),
    await Hive.openBox<String>(HiveBoxes.inventory),
    await Hive.openBox<String>(HiveBoxes.premium),
    await Hive.openBox<String>(HiveBoxes.daily),
    await Hive.openBox<String>(HiveBoxes.shop),
    await Hive.openBox<String>(HiveBoxes.unfinished),
  );

  final Box<String> _settings;
  final Box<String> _progress;
  final Box<String> _inventory;
  final Box<String> _premium;
  final Box<String> _daily;
  final Box<String> _shop;
  final Box<String> _unfinished;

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
  Future<Settings> settings() async =>
      _read(_settings, Settings.fromJson) ?? const Settings();

  @override
  Future<void> saveSettings(Settings settings) =>
      _settings.put(key, jsonEncode(settings.toJson()));

  @override
  Future<Premium> premium() async =>
      _read(_premium, Premium.fromJson) ?? const Premium();

  @override
  Future<void> savePremium(Premium premium) =>
      _premium.put(key, jsonEncode(premium.toJson()));

  @override
  Future<DailyReward> dailyReward() async =>
      _read(_daily, DailyReward.fromJson) ?? const DailyReward();

  @override
  Future<void> saveDailyReward(DailyReward dailyReward) =>
      _daily.put(key, jsonEncode(dailyReward.toJson()));

  @override
  Future<WeeklyDeals> weeklyDeals() async =>
      _read(_shop, WeeklyDeals.fromJson) ?? const WeeklyDeals();

  @override
  Future<void> saveWeeklyDeals(WeeklyDeals weeklyDeals) =>
      _shop.put(key, jsonEncode(weeklyDeals.toJson()));

  @override
  Future<UnfinishedLevel?> unfinishedLevel(int levelNumber) async =>
      _read(_unfinished, UnfinishedLevel.fromJson, '$levelNumber');

  @override
  Future<void> saveUnfinishedLevel(UnfinishedLevel unfinished) => _unfinished
      .put('${unfinished.levelNumber}', jsonEncode(unfinished.toJson()));

  @override
  Future<void> dropUnfinishedLevels(bool Function(int levelNumber) which) =>
      _unfinished.deleteAll([
        for (final key in _unfinished.keys.cast<String>())
          if (which(int.parse(key))) key,
      ]);

  static T? _read<T>(
    Box<String> box,
    T? Function(Map<String, Object?>) read, [
    String key = key,
  ]) {
    final raw = box.get(key);
    if (raw == null) return null;
    try {
      return read(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return null;
    }
  }
}
