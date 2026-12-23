import 'dart:ui';

/// A locked bay place breaking open once paid for (roadmap 4.10): its
/// padlock shakes harder and harder, then the plate bursts into pieces
/// and the padlock flies off.
final class Unlock {
  Unlock({required this.frame, required this.startAt, required this.speed});

  static const double seconds = 0.8;

  /// Share of [seconds] the padlock shakes before the plate bursts.
  static const double burstShare = 0.4;

  /// The bay place.
  final Rect frame;
  final double startAt;

  /// How fast the pieces fly, in logical pixels a second.
  final double speed;

  /// Whether the plate has burst yet.
  bool burst = false;

  /// From 0 to 1 at scene time [now].
  double progressAt(double now) => (now - startAt) / seconds;
}
