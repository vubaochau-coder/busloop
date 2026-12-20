import 'ad_service.dart';

bool _watching = false;

/// Plays the rewarded ad for [placement] and returns whether the reward is
/// earned. Builds without ads earn it for free (roadmap 10); an ad that is
/// not loaded yet earns nothing (the screen tells the player first).
Future<bool> watchRewardedAd(AdService ads, AdPlacement placement) async {
  if (!ads.isEnabled) return true;
  if (_watching || !ads.isReady(placement)) return false;
  _watching = true;
  try {
    return await ads.showRewarded(placement);
  } finally {
    _watching = false;
  }
}
