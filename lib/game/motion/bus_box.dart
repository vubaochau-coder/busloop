import 'dart:math' as math;
import 'dart:ui';

import 'pose.dart';

/// The rectangle a bus covers on the ground, for keeping buses apart
/// (roadmap 4.8).
final class BusBox {
  BusBox(Pose pose, {required this.halfLength, required this.halfWidth})
    : center = pose.center,
      _along = Offset(math.sin(pose.angle), -math.cos(pose.angle)),
      _across = Offset(math.cos(pose.angle), math.sin(pose.angle));

  final Offset center;
  final double halfLength;
  final double halfWidth;
  final Offset _along;
  final Offset _across;

  /// Whether this and [other] overlap (separating axis test).
  bool overlaps(BusBox other) {
    final gap = other.center - center;
    for (final axis in [_along, _across, other._along, other._across]) {
      final distance = _dot(gap, axis).abs();
      if (distance > _reach(axis) + other._reach(axis)) return false;
    }
    return true;
  }

  /// Half the extent of the box along [axis].
  double _reach(Offset axis) =>
      halfLength * _dot(_along, axis).abs() +
      halfWidth * _dot(_across, axis).abs();

  static double _dot(Offset a, Offset b) => a.dx * b.dx + a.dy * b.dy;
}
