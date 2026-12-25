import 'dart:math' as math;
import 'dart:ui';

/// Where a bus is drawn: its center and its angle, clockwise from facing up.
final class Pose {
  const Pose(this.center, this.angle, {this.scale = 1});

  final Offset center;

  /// Radians; 0 faces up, pi / 2 faces right.
  final double angle;

  /// Above 1 while the crane lifts the bus.
  final double scale;

  /// Radians from this pose to [other] the short way round, clockwise
  /// above 0.
  double turnTo(Pose other) =>
      math.atan2(math.sin(other.angle - angle), math.cos(other.angle - angle));
}
