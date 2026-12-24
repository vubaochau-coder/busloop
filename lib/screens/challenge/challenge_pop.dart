import 'dart:math' as math;

/// The turn of a day just solved into a star (roadmap 9), by the progress
/// `t` of its animation from 0 to 1: the day grows, flips to a star at its
/// biggest while sparks fly out, overshoots and settles.
abstract final class ChallengePop {
  /// When the number turns into a star.
  static const double flip = 0.35;

  static double scaleAt(double t) {
    if (t < flip) return 1 + 0.45 * math.sin(t / flip * math.pi / 2);
    if (t < 0.55) return 1.45 - 0.6 * (t - flip) / 0.2;
    if (t < 0.75) return 0.85 + 0.15 * (t - 0.55) / 0.2;
    return 1;
  }

  /// Progress of the sparks, or `null` when there are none.
  static double? sparksAt(double t) {
    if (t < flip || t >= 0.85) return null;
    return (t - flip) / (0.85 - flip);
  }

  /// The small bounce of the ring as it lands on the next day, by the
  /// progress of its own animation.
  static double arriveAt(double t) => 1 + 0.25 * math.sin(t * math.pi);
}
