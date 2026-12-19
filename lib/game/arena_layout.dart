import 'dart:ui';

import 'rect_road_geometry.dart';

/// Where the depot sits under the loop, in tiles: lanes 2 tiles wide with a
/// 1-tile gap, centered, each showing [visibleBuses] buses front first.
final class ArenaLayout {
  ArenaLayout(this.geometry, this.laneCount);

  final RectRoadGeometry geometry;
  final int laneCount;

  static const int visibleBuses = 2;
  static const double busLength = 3;
  static const double laneWidth = 2;
  static const double laneGap = 1;

  /// Top of the depot: just under the start of the entry road.
  double get depotTop => geometry.entryBottom + 0.5;

  double get depotHeight => visibleBuses * (busLength + 0.5);

  /// Size of everything drawn, in tiles.
  Size get size => Size(geometry.width, depotTop + depotHeight + 0.5);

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
