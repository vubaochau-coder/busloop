import 'dart:math' as math;
import 'dart:ui';

import 'pose.dart';

/// A road path through corner points, with every corner rounded by a
/// quadratic curve, measured by distance (roadmap 4.8).
final class PathTrack {
  PathTrack._(this._points, this._distances);

  /// The path through [corners], each corner rounded with [radius].
  factory PathTrack.through(List<Offset> corners, double radius) {
    final points = _withoutRepeats(corners, 0.5);
    final smooth = <Offset>[points.first];
    for (var i = 1; i < points.length - 1; i++) {
      final last = i == points.length - 2;
      smooth.addAll(
        _corner(points[i - 1], points[i], points[i + 1], radius, last: last),
      );
    }
    smooth.add(points.last);
    final track = _withoutRepeats(smooth, 0.3);
    final distances = <double>[0];
    for (var i = 1; i < track.length; i++) {
      distances.add(distances.last + (track[i] - track[i - 1]).distance);
    }
    return PathTrack._(track, distances);
  }

  final List<Offset> _points;
  final List<double> _distances;

  double get length => _distances.last;

  /// The pose [distance] along the path, facing the way of travel.
  Pose poseAt(double distance) {
    if (_points.length < 2) return Pose(_points.first, 0);
    var i = 1;
    while (i < _points.length - 1 && _distances[i] < distance) {
      i++;
    }
    final a = _points[i - 1];
    final b = _points[i];
    final span = _distances[i] - _distances[i - 1];
    final t = span == 0
        ? 0.0
        : ((distance - _distances[i - 1]) / span).clamp(0.0, 1.0);
    final step = b - a;
    return Pose(a + step * t, math.atan2(step.dx, -step.dy));
  }

  /// Poses every [step] along the path from [from] to its end, the end
  /// included.
  List<Pose> posesFrom(double from, double step) => [
    for (var d = from; d < length; d += step) poseAt(d),
    poseAt(length),
  ];

  static List<Offset> _withoutRepeats(List<Offset> points, double gap) {
    final kept = <Offset>[points.first];
    for (final point in points.skip(1)) {
      if ((point - kept.last).distance > gap) kept.add(point);
    }
    return kept;
  }

  /// The rounded corner at [v] between [a] and [b], or [v] itself when the
  /// three points are in line. The [last] corner may bend up to [b].
  static List<Offset> _corner(
    Offset a,
    Offset v,
    Offset b,
    double radius, {
    required bool last,
  }) {
    final inward = v - a;
    final outward = b - v;
    final cross = inward.dx * outward.dy - inward.dy * outward.dx;
    if (cross.abs() < 0.01) return [v];
    final r = math.min(
      radius,
      math.min(inward.distance / 2, outward.distance / (last ? 1 : 2)),
    );
    final p1 = v - inward / inward.distance * r;
    final p2 = v + outward / outward.distance * r;
    return [p1, for (var k = 1; k <= 10; k++) _quadratic(p1, v, p2, k / 10)];
  }

  static Offset _quadratic(Offset p1, Offset c, Offset p2, double t) {
    final u = 1 - t;
    return p1 * (u * u) + c * (2 * u * t) + p2 * (t * t);
  }
}
