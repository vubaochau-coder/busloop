import 'dart:math' as math;
import 'dart:ui';

import '../engine/legacy/layout/layout.dart';
import '../engine/legacy/math/fixed_point.dart';
import 'road_pose.dart';

/// One piece of a road: a straight from `start` along unit `dir`, or a
/// quarter circle around `start` beginning at angle `dir.dx`, turning by
/// `dir.dy` (±1) radians per tile.
typedef _Piece = ({bool arc, Offset start, Offset dir, double length});

/// Turns engine positions (`s` in units) on the rectangle layout into tile
/// coordinates for drawing. Drawing only: doubles are fine here.
///
/// Tile coordinates: the zone covers x ∈ [2, 2 + columns], y ∈ [2, 2 + rows];
/// the 2-tile road around it has its centerline 1 tile away. The entry road
/// comes up from below at x = 1 and turns right into the bottom edge.
final class RectRoadGeometry {
  RectRoadGeometry(this.layout)
    : _loop = _loopPieces(layout),
      _entry = _entryPieces(layout),
      _exit = [
        (
          arc: false,
          start: Offset(2.0 + layout.columnCount, 3.0 + layout.visibleRows),
          dir: const Offset(1, 0),
          length: layout.exitLength / unitsPerTile,
        ),
      ];

  final Layout layout;
  final List<_Piece> _loop;
  final List<_Piece> _entry;
  final List<_Piece> _exit;

  /// Corner length in tiles, the same as the engine's.
  static final double arcTiles = quarterArcLength(unitsPerTile) / unitsPerTile;

  /// Width of the whole layout in tiles (zone plus road on both sides).
  double get width => layout.columnCount + 4.0;

  /// Bottom of the loop's road, in tiles.
  double get loopBottom => layout.visibleRows + 4.0;

  /// Bottom of the entry road, where buses from the depot appear.
  double get entryBottom => loopBottom + _entry.first.length;

  RoadPose onLoop(int s) => _pose(_loop, s / unitsPerTile);

  RoadPose onEntry(int s) => _pose(_entry, s / unitsPerTile);

  RoadPose onExit(int s) => _pose(_exit, s / unitsPerTile);

  /// Points along the loop centerline, for drawing the road.
  List<Offset> loopOutline(int steps) => [
    for (var i = 0; i <= steps; i++)
      onLoop(layout.perimeter * i ~/ steps).position,
  ];

  /// Points along the entry road, for drawing it.
  List<Offset> entryOutline(int steps) => [
    for (var i = 0; i <= steps; i++)
      onEntry(layout.entryLength * i ~/ steps).position,
  ];

  static RoadPose _pose(List<_Piece> pieces, double s) {
    var rest = s;
    for (final piece in pieces) {
      if (rest <= piece.length || identical(piece, pieces.last)) {
        return piece.arc ? _arcPose(piece, rest) : _straightPose(piece, rest);
      }
      rest -= piece.length;
    }
    throw StateError('empty road');
  }

  static RoadPose _straightPose(_Piece piece, double t) => RoadPose(
    piece.start + piece.dir * t,
    math.atan2(piece.dir.dy, piece.dir.dx),
  );

  static RoadPose _arcPose(_Piece piece, double t) {
    final turn = piece.dir.dy;
    final theta = piece.dir.dx + turn * t;
    final position = piece.start + Offset(math.cos(theta), math.sin(theta));
    return RoadPose(position, theta + turn * math.pi / 2);
  }

  static List<_Piece> _loopPieces(Layout layout) {
    final w = layout.columnCount.toDouble();
    final h = layout.visibleRows.toDouble();
    _Piece straight(double x, double y, double dx, double dy, double l) =>
        (arc: false, start: Offset(x, y), dir: Offset(dx, dy), length: l);
    _Piece corner(double x, double y, double from) => (
      arc: true,
      start: Offset(x, y),
      dir: Offset(from, -1),
      length: arcTiles,
    );
    return [
      straight(2, h + 3, 1, 0, w),
      corner(w + 2, h + 2, math.pi / 2),
      straight(w + 3, h + 2, 0, -1, h),
      corner(w + 2, 2, 0),
      straight(w + 2, 1, -1, 0, w),
      corner(2, 2, -math.pi / 2),
      straight(1, 2, 0, 1, h),
      corner(2, h + 2, math.pi),
    ];
  }

  static List<_Piece> _entryPieces(Layout layout) {
    final h = layout.visibleRows.toDouble();
    final straightLength = layout.entryLength / unitsPerTile - arcTiles;
    return [
      (
        arc: false,
        start: Offset(1, h + 4 + straightLength),
        dir: const Offset(0, -1),
        length: straightLength,
      ),
      (
        arc: true,
        start: Offset(2, h + 4),
        dir: const Offset(math.pi, 1),
        length: arcTiles,
      ),
    ];
  }
}
