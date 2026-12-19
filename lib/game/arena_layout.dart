import 'dart:ui';

import 'rect_road_geometry.dart';

/// Where the depot sits under the loop, in tiles: lanes 2 tiles wide with a
/// 1-tile gap, centered, buses front first. The depot reaches down to the
/// bottom of the screen; buses that do not fit are simply cut off.
final class ArenaLayout {
  ArenaLayout(this.geometry, this.laneCount);

  final RectRoadGeometry geometry;
  final int laneCount;

  /// Buses per lane that must fit when choosing the zoom.
  static const int minVisibleBuses = 2;

  /// Space one depot bus takes in its lane, gap included.
  static const double busPitch = 3.2;
  static const double laneWidth = 2;
  static const double laneGap = 1;

  /// Height of the depot, set by the game to fill the screen.
  double depotHeight = minVisibleBuses * busPitch;

  /// Top of the depot: just under the start of the entry road.
  double get depotTop => geometry.entryBottom + 0.5;

  /// Center of the loop badge: between the loop and the depot.
  Offset get badgeCenter =>
      Offset(geometry.width / 2, (geometry.loopBottom + depotTop) / 2);

  /// Size that must fit on screen, in tiles.
  Size get minSize =>
      Size(geometry.width, depotTop + minVisibleBuses * busPitch);

  /// Size of everything drawn, in tiles.
  Size get size => Size(geometry.width, depotTop + depotHeight);

  double laneLeft(int lane) {
    final total = laneCount * laneWidth + (laneCount - 1) * laneGap;
    return (geometry.width - total) / 2 + lane * (laneWidth + laneGap);
  }

  /// The lane under [point] (tiles), or `null`.
  int? laneAt(Offset point) {
    if (point.dy < depotTop - 0.5) return null;
    for (var lane = 0; lane < laneCount; lane++) {
      final left = laneLeft(lane);
      if (point.dx >= left - 0.4 && point.dx <= left + laneWidth + 0.4) {
        return lane;
      }
    }
    return null;
  }
}
