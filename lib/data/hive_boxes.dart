/// Names of the Hive boxes (docs/roadmap.md 3.3).
///
/// Never rename a box once released: players would lose that data. Change
/// the stored shape by migrating inside the box; bump the `_vN` suffix only
/// when unavoidable, with code that moves the old data over.
abstract final class HiveBoxes {
  /// Sound, music, volumes, language (old saves may also hold the speed
  /// and vibration, ignored).
  static const settings = 'busloop_settings_v1';

  /// Current level, levels won, jams and revives.
  static const progress = 'busloop_progress_v1';

  /// Coins and boosters.
  static const inventory = 'busloop_inventory_v1';

  /// The "no ads" pack and booster packs bought but not given yet.
  static const premium = 'busloop_premium_v1';

  /// The last daily reward claimed and how many so far.
  static const daily = 'busloop_daily_v1';

  /// The week of the last weekly deal bought in the coin shop, by booster.
  static const shop = 'busloop_shop_v1';

  /// The last "not now" to a Google Play update (`lib/update/`).
  static const update = 'busloop_update_v1';
}
