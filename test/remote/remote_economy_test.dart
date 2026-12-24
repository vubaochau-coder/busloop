import 'package:busloop/ads/interstitial_policy_config.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/remote/default_remote_values.dart';
import 'package:busloop/remote/remote_economy.dart';
import 'package:busloop/remote/remote_keys.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults are the packaged economy and ad frequency', () {
    const remote = RemoteEconomy(DefaultRemoteValues());
    const economy = EconomyConfig();
    expect(remote.economy.winCoins, economy.winCoins);
    expect(remote.economy.boosterPrice, economy.boosterPrice);
    expect(remote.economy.revivePrice, economy.revivePrice);
    expect(remote.economy.packCoins, economy.packCoins);
    expect(remote.economy.comboBoosters, economy.comboBoosters);
    expect(remote.economy.comboPrice, economy.comboPrice);
    expect(remote.economy.weeklyBoosters, economy.weeklyBoosters);
    expect(remote.economy.weeklyPrice, economy.weeklyPrice);
    expect(remote.economy.unlockLevels, economy.unlockLevels);
    const ads = InterstitialPolicyConfig();
    expect(remote.interstitial.firstLevel, ads.firstLevel);
    expect(remote.interstitial.everyWins, ads.everyWins);
    expect(remote.interstitial.minInterval, ads.minInterval);
  });

  test('remote values change prices and frequency, not unlock levels', () {
    const remote = RemoteEconomy(
      DefaultRemoteValues({
        RemoteKeys.boosterPrice: 80,
        RemoteKeys.weeklyPrice: 40,
        RemoteKeys.interstitialEveryWins: 3,
        RemoteKeys.interstitialMinSeconds: 90,
      }),
    );
    expect(remote.economy.boosterPrice, 80);
    expect(remote.economy.weeklyPrice, 40);
    expect(remote.economy.unlockLevels, const EconomyConfig().unlockLevels);
    expect(remote.interstitial.everyWins, 3);
    expect(remote.interstitial.minInterval, const Duration(seconds: 90));
  });
}
