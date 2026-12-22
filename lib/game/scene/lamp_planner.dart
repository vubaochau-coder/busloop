import 'dart:ui';

import '../layout/scene_layout.dart';
import 'scenery_planner.dart';

/// Places street lamps on the free ground of a [SceneLayout] (roadmap
/// 6.2): beside the passenger columns near the curb, down the lawn on
/// both sides of the ring road and between the ring and the lot, and
/// under the ring. Never on a road, the
/// lot, the station or a column. Each lamp is its center and the size of
/// one of its sprite pixels.
final class LampPlanner {
  const LampPlanner(this.layout);

  final SceneLayout layout;

  /// Width of a lamp, in its sprite pixels, with a pixel to spare.
  static const double _size = 9;

  List<({Offset at, double pixel})> plan() {
    final l = layout;
    final scenery = SceneryPlanner(l);
    final zone = l.zoneTile / 16;
    final lot = l.tile / 16;
    final lamps = <({Offset at, double pixel})>[];
    for (final side in scenery.zoneSides) {
      final at = Offset(side.center.dx, l.curbY - 0.5 * l.zoneTile);
      if (_fits(side, at, zone)) lamps.add((at: at, pixel: zone));
    }
    final sides = scenery.lotSides;
    for (final side in sides.take(4)) {
      // Narrow strips get slightly smaller lamps, down to 3/4 size.
      final pixel = side.width / _size < lot ? side.width / _size : lot;
      if (pixel < lot * 0.75) continue;
      final step = 4 * l.tile;
      for (var y = side.top + l.tile * 0.6; y < l.lotBottom; y += step) {
        final at = Offset(side.center.dx, y);
        if (_fits(side, at, pixel)) lamps.add((at: at, pixel: pixel));
      }
    }
    final below = sides[4];
    for (final x in [l.ringLeftX, l.size.width / 2, l.ringRightX]) {
      final at = Offset(x, below.top + l.tile * 0.6);
      if (_fits(below, at, lot)) lamps.add((at: at, pixel: lot));
    }
    return lamps;
  }

  static bool _fits(Rect rect, Offset at, double pixel) =>
      rect.deflate(_size / 2 * pixel - 0.01).contains(at);
}
