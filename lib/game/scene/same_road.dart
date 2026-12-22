import 'dart:math' as math;

import '../motion/pose.dart';

/// Tells where two buses drive the same road the same way: a bus coming
/// up behind another there follows it like traffic (roadmap 4.8).
final class SameRoad {
  const SameRoad(this.tile);

  final double tile;

  /// Most a bus faces away from a road, in radians, and still drives it.
  static const double sameWay = 0.35;

  /// Whether [path] passes where [pose] stands, facing the same way.
  bool along(List<Pose> path, Pose pose) => at(path, pose) >= 0;

  /// The first step of [path] where [pose] stands facing the same way,
  /// or -1.
  int at(List<Pose> path, Pose pose) {
    for (var i = 0; i < path.length; i++) {
      final step = path[i];
      if ((step.center - pose.center).distance > tile / 4) continue;
      final turn = (step.angle - pose.angle) % (2 * math.pi);
      if (math.min(turn, 2 * math.pi - turn) <= sameWay) return i;
    }
    return -1;
  }
}
