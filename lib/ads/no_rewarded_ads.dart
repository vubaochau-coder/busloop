import 'rewarded_ads.dart';
import 'rewarded_placement.dart';

/// [RewardedAds] for builds without ads (until stage 7): the reward is
/// earned at once, like Akari's builds without ads.
final class NoRewardedAds implements RewardedAds {
  const NoRewardedAds();

  @override
  Future<bool> show(RewardedPlacement placement) async => true;
}
