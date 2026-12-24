import '../ads/interstitial_policy_config.dart';
import '../economy/economy_config.dart';

/// Remote Config keys and their packaged defaults, taken from
/// [EconomyConfig] and [InterstitialPolicyConfig] so the two never drift.
abstract final class RemoteKeys {
  static const winCoins = 'win_coins';
  static const winAdMultiplier = 'win_ad_multiplier';
  static const boosterPrice = 'booster_price';
  static const revivePrice = 'revive_price';
  static const bayPrice = 'bay_price';
  static const unlockGift = 'unlock_gift';
  static const packBoosters = 'pack_boosters';
  static const packCoins = 'pack_coins';
  static const premiumCoins = 'premium_coins';
  static const comboBoosters = 'combo_boosters';
  static const comboPrice = 'combo_price';
  static const weeklyBoosters = 'weekly_boosters';
  static const weeklyPrice = 'weekly_price';
  static const interstitialFirstLevel = 'interstitial_first_level';
  static const interstitialEveryWins = 'interstitial_every_wins';
  static const interstitialMinSeconds = 'interstitial_min_seconds';

  static final Map<String, int> defaults = _defaults();

  static Map<String, int> _defaults() {
    const economy = EconomyConfig();
    const ads = InterstitialPolicyConfig();
    return {
      winCoins: economy.winCoins,
      winAdMultiplier: economy.winAdMultiplier,
      boosterPrice: economy.boosterPrice,
      revivePrice: economy.revivePrice,
      bayPrice: economy.bayPrice,
      unlockGift: economy.unlockGift,
      packBoosters: economy.packBoosters,
      packCoins: economy.packCoins,
      premiumCoins: economy.premiumCoins,
      comboBoosters: economy.comboBoosters,
      comboPrice: economy.comboPrice,
      weeklyBoosters: economy.weeklyBoosters,
      weeklyPrice: economy.weeklyPrice,
      interstitialFirstLevel: ads.firstLevel,
      interstitialEveryWins: ads.everyWins,
      interstitialMinSeconds: ads.minInterval.inSeconds,
    };
  }
}
