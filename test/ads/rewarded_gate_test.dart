import 'package:busloop/ads/ad_service.dart';
import 'package:busloop/ads/no_ad_service.dart';
import 'package:busloop/ads/rewarded_gate.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class LoadedAds extends AdService {
  LoadedAds({required this.ready});

  final bool ready;
  int shown = 0;

  @override
  bool get isEnabled => true;

  @override
  bool isReady(AdPlacement placement) => ready;

  @override
  ValueListenable<bool> get privacyOptionsRequired => ValueNotifier(false);

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> showRewarded(AdPlacement placement) async {
    shown++;
    return true;
  }

  @override
  Future<void> onLevelCompleteExit(int levelNumber) async {}

  @override
  Future<void> showPrivacyOptions() async {}
}

void main() {
  test('builds without ads give the reward for free', () async {
    expect(await watchRewardedAd(NoAdService(), AdPlacement.revive), isTrue);
  });

  test('an ad not loaded yet earns nothing and shows nothing', () async {
    final ads = LoadedAds(ready: false);
    expect(await watchRewardedAd(ads, AdPlacement.revive), isFalse);
    expect(ads.shown, 0);
  });

  test('a loaded ad is shown and pays out', () async {
    final ads = LoadedAds(ready: true);
    expect(await watchRewardedAd(ads, AdPlacement.doubleCoins), isTrue);
    expect(ads.shown, 1);
  });
}
