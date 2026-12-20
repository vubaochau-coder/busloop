import 'admob_test_ids.dart';

/// Pixel Bus Loop ad units on AdMob (not secret: they ship inside the APK).
/// The matching app ID is in android/app/build.gradle.kts.
///
/// The AdMob app is not created yet: these are Google's test units, so
/// internal builds show sample ads. Replace them (and the app ID) before the
/// first store build (roadmap Backlog).
class AppAdMobIds {
  AppAdMobIds._();

  /// Unit "revive" / "double_coins" (rewarded).
  static const rewarded = AdMobTestIds.rewarded;

  /// Unit "level_complete" (interstitial).
  static const interstitial = AdMobTestIds.interstitial;
}
