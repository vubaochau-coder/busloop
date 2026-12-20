import 'interstitial_policy_config.dart';

/// Decides when to show an interstitial on leaving the win card
/// (roadmap 10):
///
/// - never after levels below [InterstitialPolicyConfig.firstLevel];
/// - then once every [InterstitialPolicyConfig.everyWins] wins;
/// - and at least [InterstitialPolicyConfig.minInterval] apart (counted
///   from app start before the first one). Rewarded ads do not count.
///
/// If an ad is due but not loaded, the next win tries again.
class InterstitialPolicy {
  InterstitialPolicy({
    this.config = const InterstitialPolicyConfig(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _since = _clock();
  }

  final InterstitialPolicyConfig config;
  final DateTime Function() _clock;

  /// App start, or the last interstitial shown.
  late DateTime _since;

  /// Wins counted since the last interstitial (ad-free levels excluded).
  int _wins = 0;

  /// The player leaves the win card of [levelNumber]: is an interstitial
  /// due?
  bool shouldShowAfterWin(int levelNumber) {
    if (levelNumber < config.firstLevel) return false;
    _wins++;
    if (_wins < config.everyWins) return false;
    return _clock().difference(_since) >= config.minInterval;
  }

  /// Records that an interstitial was just shown.
  void recordInterstitialShown() {
    _since = _clock();
    _wins = 0;
  }
}
