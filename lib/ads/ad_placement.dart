/// Full-screen ad formats.
enum AdFormat { rewarded, interstitial }

/// Where the game shows ads (roadmap 10). The game only knows these
/// placements, never the ad network behind them; each has a stable [id] for
/// revenue reports per placement.
enum AdPlacement {
  /// First revive of a level.
  revive('revive', AdFormat.rewarded),

  /// Opening a locked bay without enough coins.
  openBay('open_bay', AdFormat.rewarded),

  /// Doubling the coins of a win.
  doubleCoins('double_coins', AdFormat.rewarded),

  /// Doubling the daily reward.
  dailyReward('daily_reward', AdFormat.rewarded),

  /// Leaving the win card for the next level.
  levelComplete('level_complete', AdFormat.interstitial);

  const AdPlacement(this.id, this.format);

  final String id;
  final AdFormat format;
}
