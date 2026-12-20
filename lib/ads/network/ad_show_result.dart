/// Result of showing a full-screen ad.
class AdShowResult {
  const AdShowResult({required this.shown, this.rewarded = false});

  static const notShown = AdShowResult(shown: false);

  /// The ad actually appeared.
  final bool shown;

  /// Watched long enough for the reward (rewarded ads only).
  final bool rewarded;
}
