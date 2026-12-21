import 'dart:ui';

import '../layout/scene_layout.dart';
import 'scenery_kind.dart';
import 'scenery_spot.dart';

/// Places grass, flowers, bushes and butterflies on the free ground of a
/// [SceneLayout] (roadmap 6.2): beside the passenger columns and all
/// around the ring road, never on a road, the lot or a column. Spots come
/// from a hash of their place, so they stay put from frame to frame.
final class SceneryPlanner {
  const SceneryPlanner(this.layout);

  final SceneLayout layout;

  /// Widest sprite, in sprite pixels: a spot only goes where it fits.
  static const int _widest = 12;
  static const int _tallest = 9;

  /// Free ground beside the passenger columns, scaled to zone tiles.
  List<Rect> get zoneSides {
    final l = layout;
    final right = l.zoneLeft + l.zoneWidth;
    return [
      Rect.fromLTRB(0, l.doorstepY, l.zoneLeft, l.curbY),
      Rect.fromLTRB(right, l.doorstepY, l.size.width, l.curbY),
    ];
  }

  /// Free ground around the ring road and inside it, beside the lot.
  List<Rect> get lotSides {
    final l = layout;
    final outerLeft = l.ringLeftX - l.ring / 2;
    final outerRight = l.ringRightX + l.ring / 2;
    final top = l.roadBottom + l.tile / 4;
    final ringBottom = l.lotBottom + l.ring;
    return [
      Rect.fromLTRB(0, top, outerLeft, l.size.height),
      Rect.fromLTRB(outerRight, top, l.size.width, l.size.height),
      Rect.fromLTRB(outerLeft + l.ring, l.lotTop, l.lotLeft, l.lotBottom),
      Rect.fromLTRB(
        l.lotLeft + l.lotWidth * l.tile,
        l.lotTop,
        outerRight - l.ring,
        l.lotBottom,
      ),
      Rect.fromLTRB(outerLeft, ringBottom, outerRight, l.size.height),
    ];
  }

  List<ScenerySpot> plan() {
    final l = layout;
    final spots = <ScenerySpot>[];
    var region = 0;
    for (final rect in zoneSides) {
      spots.addAll(_fill(rect, l.zoneTile / 16, region++, plants: _zonePlants));
      final butterfly = _butterfly(rect, l.zoneTile / 16, region);
      if (butterfly != null) spots.add(butterfly);
    }
    for (final rect in lotSides) {
      spots.addAll(_fill(rect, l.tile / 16, region++, plants: _lotPlants));
    }
    return spots;
  }

  static const _zonePlants = [
    SceneryKind.tuft,
    SceneryKind.redFlower,
    SceneryKind.yellowFlower,
    SceneryKind.whiteFlower,
    SceneryKind.tuft,
  ];

  static const _lotPlants = [
    SceneryKind.tuft,
    SceneryKind.bush,
    SceneryKind.yellowFlower,
    SceneryKind.tuft,
    SceneryKind.whiteFlower,
    SceneryKind.redFlower,
  ];

  /// One spot in most cells of a grid of tiles over [rect], each moved a
  /// little inside its cell.
  List<ScenerySpot> _fill(
    Rect rect,
    double pixel,
    int region, {
    required List<SceneryKind> plants,
  }) {
    final cell = 16 * pixel;
    final spots = <ScenerySpot>[];
    final across = (rect.width / cell).floor();
    final down = (rect.height / cell).floor();
    for (var j = 0; j < down; j++) {
      for (var i = 0; i < across; i++) {
        final h = _hash(region, i, j);
        if (h % 5 < 2) continue;
        final kind = plants[(h >> 4) % plants.length];
        final dx = ((h >> 8) % 5 - 2) * pixel;
        final foot = Offset(
          rect.left + (i + 0.5) * cell + dx,
          rect.top + (j + 1) * cell - 2 * pixel,
        );
        if (!_fits(rect, foot, pixel)) continue;
        spots.add(
          ScenerySpot(
            kind: kind,
            foot: foot,
            pixel: pixel,
            phase: (h >> 12) % 100 / 100,
          ),
        );
      }
    }
    return spots;
  }

  /// A butterfly flying over [rect], if it has room to.
  ScenerySpot? _butterfly(Rect rect, double pixel, int region) {
    if (rect.width < 16 * pixel || rect.height < 32 * pixel) return null;
    final roam = rect.deflate(5 * pixel);
    return ScenerySpot(
      kind: SceneryKind.butterfly,
      foot: roam.center,
      pixel: pixel,
      phase: region * 2.3,
      roam: roam,
    );
  }

  static bool _fits(Rect rect, Offset foot, double pixel) {
    final half = _widest / 2 * pixel;
    return foot.dx - half >= rect.left &&
        foot.dx + half <= rect.right &&
        foot.dy - _tallest * pixel >= rect.top &&
        foot.dy <= rect.bottom;
  }

  /// A small integer hash of a grid cell, the same on every run.
  static int _hash(int region, int i, int j) {
    var h = (region * 73856093) ^ (i * 19349663) ^ (j * 83492791);
    h = ((h ^ (h >> 13)) & 0xfffff) * 1274126177;
    return (h ^ (h >> 16)) & 0x7fffffff;
  }
}
