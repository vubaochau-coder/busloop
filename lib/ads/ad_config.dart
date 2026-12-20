import 'package:flutter/foundation.dart';

import 'ad_placement.dart';
import 'admob_test_ids.dart';
import 'app_admob_ids.dart';
import 'interstitial_policy_config.dart';

/// Ad settings: unit IDs per format and the interstitial frequency (which
/// Remote Config can override).
class AdConfig {
  const AdConfig({
    required this.unitIds,
    this.interstitial = const InterstitialPolicyConfig(),
  });

  /// Ad unit ID per format.
  final Map<AdFormat, String> unitIds;

  final InterstitialPolicyConfig interstitial;

  /// Release builds use the app's units; debug / profile builds use Google's
  /// test units, so nobody taps a real ad by mistake (AdMob can suspend an
  /// account for invalid clicks).
  factory AdConfig.forBuild({
    bool release = kReleaseMode,
    InterstitialPolicyConfig interstitial = const InterstitialPolicyConfig(),
  }) => AdConfig(
    interstitial: interstitial,
    unitIds: release
        ? const {
            AdFormat.rewarded: AppAdMobIds.rewarded,
            AdFormat.interstitial: AppAdMobIds.interstitial,
          }
        : const {
            AdFormat.rewarded: AdMobTestIds.rewarded,
            AdFormat.interstitial: AdMobTestIds.interstitial,
          },
  );
}
