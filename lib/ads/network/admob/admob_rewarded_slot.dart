import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../ad_placement.dart';
import 'admob_slot.dart';

class AdMobRewardedSlot extends AdMobSlot<RewardedAd> {
  AdMobRewardedSlot({required super.unitId, required super.events});

  @override
  AdFormat get format => AdFormat.rewarded;

  @override
  void loadAd(onLoaded, onFail) => RewardedAd.load(
    adUnitId: unitId,
    request: const AdRequest(),
    rewardedAdLoadCallback: RewardedAdLoadCallback(
      onAdLoaded: onLoaded,
      onAdFailedToLoad: onFail,
    ),
  );

  @override
  void setCallback(RewardedAd ad, FullScreenContentCallback<RewardedAd> c) =>
      ad.fullScreenContentCallback = c;

  @override
  void showAd(RewardedAd ad, VoidCallback onReward) =>
      ad.show(onUserEarnedReward: (_, _) => onReward());
}
