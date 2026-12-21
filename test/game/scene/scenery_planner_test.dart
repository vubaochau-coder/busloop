import 'dart:ui';

import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/scene/scenery_kind.dart';
import 'package:busloop/game/scene/scenery_planner.dart';
import 'package:busloop/game/scene/scenery_spot.dart';
import 'package:flutter_test/flutter_test.dart';

SceneLayout _layout(int lot, int columns, {double height = 700}) =>
    SceneLayout.fit(
      size: Size(390, height),
      pixelRatio: 3,
      lotWidth: lot,
      lotHeight: lot,
      columnCount: columns,
    );

/// Everything a plant must keep off: roads, the lot, the station, the
/// passenger columns and the terminal.
List<Rect> _busy(SceneLayout l) {
  final half = l.ring / 2;
  return [
    Rect.fromLTRB(0, 0, l.size.width, l.doorstepY),
    Rect.fromLTRB(l.zoneLeft, 0, l.zoneLeft + l.zoneWidth, l.curbY),
    Rect.fromLTRB(0, l.curbY, l.size.width, l.roadBottom),
    Rect.fromLTRB(
      l.ringLeftX - half,
      l.roadBottom,
      l.ringRightX + half,
      l.lotTop,
    ),
    Rect.fromLTRB(
      l.ringLeftX - half,
      l.lotBottom,
      l.ringRightX + half,
      l.lotBottom + l.ring,
    ),
    Rect.fromLTRB(
      l.ringLeftX - half,
      l.roadBottom,
      l.ringLeftX + half,
      l.lotBottom + l.ring,
    ),
    Rect.fromLTRB(
      l.ringRightX - half,
      l.roadBottom,
      l.ringRightX + half,
      l.lotBottom + l.ring,
    ),
    Rect.fromLTWH(
      l.lotLeft,
      l.lotTop,
      l.lotWidth * l.tile,
      l.lotHeight * l.tile,
    ),
  ];
}

Rect _bounds(ScenerySpot spot) => Rect.fromLTRB(
  spot.foot.dx - 6 * spot.pixel,
  spot.foot.dy - 9 * spot.pixel,
  spot.foot.dx + 6 * spot.pixel,
  spot.foot.dy,
);

void main() {
  test('plants grow beside the columns and around the ring, never on a '
      'road, the lot, the station or a column', () {
    for (final (lot, columns) in [(6, 6), (9, 10), (11, 12)]) {
      for (final height in [560.0, 700.0, 900.0]) {
        final layout = _layout(lot, columns, height: height);
        final spots = SceneryPlanner(layout).plan();
        for (final spot in spots) {
          if (spot.kind == SceneryKind.butterfly) continue;
          final box = _bounds(spot).deflate(0.01);
          for (final busy in _busy(layout)) {
            expect(box.overlaps(busy), isFalse, reason: '$lot $height $busy');
          }
          expect(box.left, greaterThanOrEqualTo(0));
          expect(box.right, lessThanOrEqualTo(layout.size.width));
        }
      }
    }
  });

  test('a small lot leaves lawn inside the ring, and plants fill it', () {
    final layout = _layout(6, 6);
    expect(
      layout.lotLeft,
      greaterThan(layout.ringLeftX + layout.ring),
      reason: 'the L lane lines up with bay 1, far from a small lot',
    );
    final inside = SceneryPlanner(layout).plan().where(
      (spot) =>
          spot.foot.dx > layout.ringLeftX &&
          spot.foot.dx < layout.lotLeft &&
          spot.foot.dy > layout.lotTop,
    );
    expect(inside, isNotEmpty);
  });

  test('butterflies stay inside their lawn', () {
    final layout = _layout(6, 6);
    final butterflies = SceneryPlanner(
      layout,
    ).plan().where((spot) => spot.kind == SceneryKind.butterfly);
    expect(butterflies, isNotEmpty);
    for (final spot in butterflies) {
      final roam = spot.roam!;
      final lawn = SceneryPlanner(layout).zoneSides;
      expect(lawn.any((side) => side.contains(roam.center)), isTrue);
    }
  });

  test('the same layout always gets the same scenery', () {
    final a = SceneryPlanner(_layout(9, 10)).plan();
    final b = SceneryPlanner(_layout(9, 10)).plan();
    expect(a.length, b.length);
    for (var i = 0; i < a.length; i++) {
      expect(a[i].kind, b[i].kind);
      expect(a[i].foot, b[i].foot);
    }
  });
}
