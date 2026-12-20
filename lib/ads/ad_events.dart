import 'ad_placement.dart';

part 'events/ad_load_failed.dart';
part 'events/ad_loaded.dart';
part 'events/ad_paid.dart';
part 'events/ad_reward_earned.dart';
part 'events/ad_show_failed.dart';
part 'events/ad_shown.dart';

/// Ad events, to measure each placement and each ad source (useful once
/// bidding is on: which network won, and for how much).
sealed class AdEvent {
  const AdEvent({required this.format, this.placement, this.adSource});

  final AdFormat format;

  /// Null for load events (the ad is not tied to a placement yet).
  final AdPlacement? placement;

  /// The winning ad source (e.g. "AdMob Network").
  final String? adSource;
}
