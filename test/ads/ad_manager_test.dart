import 'package:busloop/ads/ad_config.dart';
import 'package:busloop/ads/ad_event_sink.dart';
import 'package:busloop/ads/ad_manager.dart';
import 'package:busloop/ads/ad_service.dart';
import 'package:busloop/ads/network/ad_network.dart';
import 'package:busloop/ads/network/ad_show_result.dart';
import 'package:busloop/ads/network/consent_gate.dart';
import 'package:busloop/ads/network/full_screen_ad_slot.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _Consent implements ConsentGate {
  @override
  Future<void> gather() async {}

  @override
  Future<bool> canRequestAds() async => true;

  @override
  Future<bool> privacyOptionsRequired() async => false;

  @override
  Future<void> showPrivacyOptions() async {}
}

/// Records whether the manager says an ad is showing while it shows.
class _Slot implements FullScreenAdSlot {
  _Slot(this.format, this.showing);

  @override
  final AdFormat format;
  final ValueListenable<bool> Function() showing;
  final seen = <bool>[];

  @override
  final ready = ValueNotifier(true);

  @override
  void load() {}

  @override
  Future<AdShowResult> show(AdPlacement placement) async {
    seen.add(showing().value);
    return const AdShowResult(shown: true, rewarded: true);
  }

  @override
  void dispose() {}
}

class _Network implements AdNetwork {
  _Network(this.showing);

  final ValueListenable<bool> Function() showing;
  final slots = <AdFormat, _Slot>{};

  @override
  final ConsentGate consent = _Consent();

  @override
  Future<void> initialize() async {}

  @override
  FullScreenAdSlot createSlot({
    required AdFormat format,
    required String unitId,
    required AdEventSink events,
  }) => slots[format] = _Slot(format, showing);
}

void main() {
  test('the game knows while a full-screen ad covers it', () async {
    late AdManager ads;
    final network = _Network(() => ads.showingFullScreen);
    ads = AdManager(
      network: network,
      config: const AdConfig(
        unitIds: {AdFormat.rewarded: 'r', AdFormat.interstitial: 'i'},
      ),
    );
    await ads.initialize();
    expect(ads.showingFullScreen.value, isFalse);
    expect(await ads.showRewarded(AdPlacement.doubleCoins), isTrue);
    expect(network.slots[AdFormat.rewarded]!.seen, [true]);
    expect(ads.showingFullScreen.value, isFalse);
  });
}
