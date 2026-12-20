import 'interstitial_policy.dart';

/// Settings of [InterstitialPolicy]; Remote Config can override them
/// (roadmap 10).
class InterstitialPolicyConfig {
  const InterstitialPolicyConfig({
    this.firstLevel = 4,
    this.everyWins = 2,
    this.minInterval = const Duration(seconds: 60),
  });

  /// No interstitial after winning a level below this one (the first levels
  /// are ad-free).
  final int firstLevel;

  /// Wins between two interstitials.
  final int everyWins;

  /// Least time between two interstitials.
  final Duration minInterval;
}
