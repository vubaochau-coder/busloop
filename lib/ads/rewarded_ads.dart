import 'rewarded_placement.dart';

/// Shows rewarded ads. Stage 7 brings the AdMob one (copied from Akari).
abstract interface class RewardedAds {
  /// Plays an ad for [placement]; true when the reward is earned.
  Future<bool> show(RewardedPlacement placement);
}
