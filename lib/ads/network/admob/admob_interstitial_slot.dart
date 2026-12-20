import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../ad_placement.dart';
import 'admob_slot.dart';

class AdMobInterstitialSlot extends AdMobSlot<InterstitialAd> {
  AdMobInterstitialSlot({required super.unitId, required super.events});

  @override
  AdFormat get format => AdFormat.interstitial;

  @override
  void loadAd(onLoaded, onFail) => InterstitialAd.load(
    adUnitId: unitId,
    request: const AdRequest(),
    adLoadCallback: InterstitialAdLoadCallback(
      onAdLoaded: onLoaded,
      onAdFailedToLoad: onFail,
    ),
  );

  @override
  void setCallback(
    InterstitialAd ad,
    FullScreenContentCallback<InterstitialAd> c,
  ) => ad.fullScreenContentCallback = c;

  @override
  void showAd(InterstitialAd ad, VoidCallback onReward) => ad.show();
}
