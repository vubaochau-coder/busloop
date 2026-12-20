/// Pixel Bus Loop ad units on AdMob (not secret: they ship inside the APK).
/// The matching app ID is in android/app/build.gradle.kts. Test devices
/// registered in AdMob still get sample ads.
class AppAdMobIds {
  AppAdMobIds._();

  /// Unit "revive_double": revive and double coins (rewarded).
  static const rewarded = 'ca-app-pub-8391885617554349/8783681332';

  /// Unit "level_complete" (interstitial).
  static const interstitial = 'ca-app-pub-8391885617554349/4844436322';
}
