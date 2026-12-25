import 'dart:math' as math;
import 'dart:ui';

import '../../economy/bus_skin.dart';
import '../../engine/model/bus_color.dart';
import '../motion/pose.dart';
import 'skin_trails.dart';

/// Buses of one [skin] driving round a small ring road, for the stage of
/// the shop (roadmap 10): long enough on the straights for the lights and
/// the dust, with bends for the tire marks. Only a picture.
final class StageDrive {
  StageDrive(this.skin, {this.effects = true});

  final BusSkin skin;

  /// Whether the driving effects show, as in the lot (a setting).
  final bool effects;

  final SkinTrails trails = SkinTrails();

  /// The buses, evenly spread round the road, and their length in tiles.
  static const colors = [BusColor.red, BusColor.blue];
  static const int length = 2;

  /// Logical pixels per sprite pixel, and the width of the road.
  static const double pixel = 2;
  static const double roadWidth = 46;

  /// Logical pixels a second.
  static const double speed = 110;

  /// The longest step of the clock: after a pause the buses go on from
  /// where they were.
  static const double maxStep = 0.05;

  /// Seconds driven so far.
  double clock = 0;

  Size _size = Size.zero;
  PathMetric? _way;

  /// The middle of the road on a stage of [size].
  static RRect ringOn(Size size) {
    final ring = (Offset.zero & size).deflate(roadWidth / 2 + 8);
    final radius = math.min(ring.shortestSide / 2, 52.0);
    return RRect.fromRectAndRadius(ring, Radius.circular(radius));
  }

  void resize(Size size) {
    if (size == _size) return;
    _size = size;
    trails.clear();
    _way = (Path()..addRRect(ringOn(size))).computeMetrics().firstOrNull;
  }

  /// Where bus [index] of [colors] is now.
  Pose poseOf(int index) {
    final way = _way;
    if (way == null) return const Pose(Offset.zero, 0);
    final start = way.length * index / colors.length;
    final at = way.getTangentForOffset((start + clock * speed) % way.length)!;
    return Pose(
      at.position,
      math.atan2(at.vector.dy, at.vector.dx) + math.pi / 2,
    );
  }

  void advance(double seconds) {
    final dt = math.min(seconds, maxStep);
    if (_way == null || dt <= 0) return;
    clock += dt;
    if (!effects || skin != BusSkin.raceCar) return;
    for (var i = 0; i < colors.length; i++) {
      trails.race(i, length, poseOf(i), pixel, dt, clock);
    }
    trails.fade(dt, clock);
  }
}
