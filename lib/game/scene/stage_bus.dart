import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/bus_color.dart';
import '../motion/pose.dart';

/// A bus parked on the stage of the shop (roadmap 10): its top left tile
/// in the lot and the way it faces ([heading], radians: 0 up, pi / 2
/// right).
final class StageBus {
  const StageBus(
    this.color, {
    required this.length,
    required this.column,
    required this.row,
    required this.heading,
  });

  final BusColor color;

  /// Tiles long.
  final int length;
  final int column;
  final int row;
  final double heading;

  int get capacity => 2 * length;

  /// Where it is parked in [lot], with tiles of [tile].
  Pose poseIn(Rect lot, double tile) {
    final sideways = math.sin(heading).abs() > 0.5;
    final long = length * tile;
    final size = sideways ? Size(long, tile) : Size(tile, long);
    final corner = lot.topLeft + Offset(column * tile, row * tile);
    return Pose((corner & size).center, heading);
  }
}
