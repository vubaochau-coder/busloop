import 'dart:async';

import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../ad_event_sink.dart';
import '../../ad_placement.dart';
import '../../ad_test_devices.dart';
import '../ad_network.dart';
import '../consent_gate.dart';
import '../full_screen_ad_slot.dart';
import 'admob_interstitial_slot.dart';
import 'admob_rewarded_slot.dart';
import 'ump_consent_gate.dart';

/// Google AdMob. Bidding with other networks only needs setup on the AdMob
/// website plus the matching adapter package (`gma_mediation_*`), not
/// changes to this class.
class AdMobNetwork implements AdNetwork {
  AdMobNetwork();

  @override
  final ConsentGate consent = UmpConsentGate();

  @override
  Future<void> initialize() async {
    // Set before starting the SDK so even the first load is a sample ad on
    // test devices.
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(testDeviceIds: AdTestDevices.ids),
    );
    await MobileAds.instance.initialize();
  }

  @override
  FullScreenAdSlot createSlot({
    required AdFormat format,
    required String unitId,
    required AdEventSink events,
  }) => switch (format) {
    AdFormat.rewarded => AdMobRewardedSlot(unitId: unitId, events: events),
    AdFormat.interstitial => AdMobInterstitialSlot(
      unitId: unitId,
      events: events,
    ),
  };
}
