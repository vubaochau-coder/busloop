import '../ads/interstitial_policy_config.dart';
import '../economy/economy_config.dart';
import 'remote_keys.dart';
import 'remote_values.dart';

/// Builds the economy and the interstitial frequency from [RemoteValues].
/// Booster unlock levels stay in the app (they shape the first levels).
class RemoteEconomy {
  const RemoteEconomy(this.values);

  final RemoteValues values;

  EconomyConfig get economy => EconomyConfig(
    winCoins: values.intOf(RemoteKeys.winCoins),
    winAdMultiplier: values.intOf(RemoteKeys.winAdMultiplier),
    boosterPrice: values.intOf(RemoteKeys.boosterPrice),
    revivePrice: values.intOf(RemoteKeys.revivePrice),
    bayPrice: values.intOf(RemoteKeys.bayPrice),
    unlockGift: values.intOf(RemoteKeys.unlockGift),
    packBoosters: values.intOf(RemoteKeys.packBoosters),
    packCoins: values.intOf(RemoteKeys.packCoins),
    premiumCoins: values.intOf(RemoteKeys.premiumCoins),
    comboBoosters: values.intOf(RemoteKeys.comboBoosters),
    comboPrice: values.intOf(RemoteKeys.comboPrice),
    weeklyBoosters: values.intOf(RemoteKeys.weeklyBoosters),
    weeklyPrice: values.intOf(RemoteKeys.weeklyPrice),
  );

  InterstitialPolicyConfig get interstitial => InterstitialPolicyConfig(
    firstLevel: values.intOf(RemoteKeys.interstitialFirstLevel),
    everyWins: values.intOf(RemoteKeys.interstitialEveryWins),
    minInterval: Duration(
      seconds: values.intOf(RemoteKeys.interstitialMinSeconds),
    ),
  );
}
