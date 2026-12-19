import 'dart:ui';

/// Where something on a road is drawn: position in tiles and heading in
/// radians (0 = right, π/2 = down, screen coordinates).
final class RoadPose {
  const RoadPose(this.position, this.angle);

  final Offset position;
  final double angle;
}
