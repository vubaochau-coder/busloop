import '../engine/commands/booster_kind.dart';
import 'daily_prize.dart';

/// Prices and rewards (roadmap 10). Defaults packaged in the app; Remote
/// Config may override the numbers (`RemoteEconomy`). Never the difficulty
/// (roadmap 8.5).
final class EconomyConfig {
  const EconomyConfig({
    this.winCoins = 10,
    this.winAdMultiplier = 2,
    this.boosterPrice = 100,
    this.revivePrice = 150,
    this.bayPrice = 100,
    this.unlockGift = 2,
    this.packBoosters = 3,
    this.packCoins = 300,
    this.premiumCoins = 500,
    this.comboBoosters = 3,
    this.comboPrice = 270,
    this.weeklyBoosters = 1,
    this.weeklyPrice = 100,
    this.unlockLevels = const {BoosterKind.crane: 3, BoosterKind.recolor: 7},
    this.dailyPrizes = defaultDailyPrizes,
  });

  /// The seven days of the daily reward (roadmap 10): coins growing through
  /// the week, a booster on days 3 and 5, a big prize on day 7.
  static const defaultDailyPrizes = [
    DailyPrize(coins: 20),
    DailyPrize(coins: 30),
    DailyPrize(boosters: {BoosterKind.crane: 1}),
    DailyPrize(coins: 40),
    DailyPrize(boosters: {BoosterKind.recolor: 1}),
    DailyPrize(coins: 60),
    DailyPrize(
      coins: 100,
      boosters: {BoosterKind.crane: 1, BoosterKind.recolor: 1},
    ),
  ];

  /// Coins for winning a level.
  final int winCoins;

  /// Watching an ad on the win card multiplies [winCoins] by this.
  final int winAdMultiplier;

  /// Coins for one booster when none is left.
  final int boosterPrice;

  /// Coins for a revive after the first one of a level (which is an ad).
  final int revivePrice;

  /// Coins to open a locked bay (roadmap 4.10); short of them, an ad.
  final int bayPrice;

  /// Boosters of a kind given when it unlocks.
  final int unlockGift;

  /// Boosters of each kind in a bought booster pack.
  final int packBoosters;

  /// Coins in a bought booster pack.
  final int packCoins;

  /// Coins given at once when Premium is bought.
  final int premiumCoins;

  /// Boosters of one kind in a combo of the coin shop.
  final int comboBoosters;

  /// Coins for a combo of the coin shop.
  final int comboPrice;

  /// Boosters of each kind in the weekly pack of the coin shop.
  final int weeklyBoosters;

  /// Coins for the weekly pack of the coin shop (once a week).
  final int weeklyPrice;

  /// The level from which each booster can be used.
  final Map<BoosterKind, int> unlockLevels;

  /// The prizes of the daily reward, one per day, going round (packaged in
  /// the app; Remote Config does not change them).
  final List<DailyPrize> dailyPrizes;

  bool isUnlocked(BoosterKind kind, int levelNumber) =>
      levelNumber >= (unlockLevels[kind] ?? 1);
}
