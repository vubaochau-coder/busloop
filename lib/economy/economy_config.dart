import '../engine/legacy/commands/booster_kind.dart';

/// Prices and rewards (roadmap 10). Defaults packaged in the app; Remote
/// Config may override the numbers (`RemoteEconomy`). Never the difficulty
/// (roadmap 8.5).
final class EconomyConfig {
  const EconomyConfig({
    this.winCoins = 10,
    this.winAdMultiplier = 2,
    this.boosterPrice = 100,
    this.revivePrice = 150,
    this.unlockGift = 2,
    this.packBoosters = 3,
    this.packCoins = 300,
    this.unlockLevels = const {
      BoosterKind.clearCurb: 3,
      BoosterKind.extraLoopPlace: 5,
      BoosterKind.shuffleLanes: 7,
    },
  });

  /// Coins for winning a level.
  final int winCoins;

  /// Watching an ad on the win card multiplies [winCoins] by this.
  final int winAdMultiplier;

  /// Coins for one booster when none is left.
  final int boosterPrice;

  /// Coins for a revive after the first one of a level (which is an ad).
  final int revivePrice;

  /// Boosters of a kind given when it unlocks.
  final int unlockGift;

  /// Boosters of each kind in a bought booster pack.
  final int packBoosters;

  /// Coins in a bought booster pack.
  final int packCoins;

  /// The level from which each booster can be used.
  final Map<BoosterKind, int> unlockLevels;

  bool isUnlocked(BoosterKind kind, int levelNumber) =>
      levelNumber >= (unlockLevels[kind] ?? 1);
}
