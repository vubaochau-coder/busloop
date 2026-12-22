import 'package:flutter/foundation.dart';

import 'ad_placement.dart';
import 'no_ad_service.dart';

export 'ad_placement.dart';

/// Ads as the game sees them: placements only ([AdPlacement]), no ad
/// network. The real implementation is `AdManager`; tests and builds
/// without ads (iOS, web) use [NoAdService].
abstract class AdService {
  const AdService();

  /// Whether this build has ads. Without them, the game gives for free what
  /// would otherwise cost an ad.
  bool get isEnabled;

  /// The ad for [placement] is loaded and can be shown right away.
  bool isReady(AdPlacement placement);

  /// Whether settings need an "Ad privacy" entry (players in regions with
  /// consent rules such as GDPR must be able to change their choice).
  ValueListenable<bool> get privacyOptionsRequired;

  /// Asks for consent if needed, starts the SDK and preloads ads.
  Future<void> initialize();

  /// Shows the rewarded ad for [placement] and waits until it closes.
  /// Returns true if it was watched long enough to earn the reward.
  Future<bool> showRewarded(AdPlacement placement);

  /// The player leaves the win card of [levelNumber]. May show an
  /// interstitial (within the frequency cap) and waits until it closes.
  Future<void> onLevelCompleteExit(int levelNumber);

  /// True while a full-screen ad covers the game. AdMob's ad screen is
  /// translucent, so the app only turns `inactive`: the background music
  /// listens here to pause.
  ValueListenable<bool> get showingFullScreen => _never;

  static final _never = ValueNotifier(false);

  /// Opens the ad consent choices again.
  Future<void> showPrivacyOptions();
}
