import 'dart:math' as math;
import 'dart:ui';

import 'package:busloop/engine/model/station.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/path_track.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

SceneLayout _layout({
  double ratio = 3,
  double height = 640,
  double width = 360,
}) => SceneLayout.fit(
  size: Size(width, height),
  pixelRatio: ratio,
  lotWidth: 11,
  lotHeight: 11,
  columnCount: 12,
);

void main() {
  test('tiles are whole steps of 16 screen pixels unless that costs '
      'more than a tenth of their size', () {
    for (final ratio in [2.0, 2.75, 3.0, 3.5]) {
      for (final height in [520.0, 640.0, 760.0]) {
        final layout = _layout(ratio: ratio, height: height);
        for (final size in [layout.busTile, layout.zoneTile]) {
          final steps = size * ratio / 16;
          final whole = (steps - steps.roundToDouble()).abs() < 1e-9;
          final costly = steps.floor() < steps * (1 - SceneLayout.maxSnapLoss);
          expect(whole || costly, isTrue, reason: '$ratio $height');
        }
      }
    }
  });

  test('lot tiles are 16 to 18 sprite pixels around buses of 16', () {
    for (final ratio in [2.0, 2.75, 3.0, 3.5]) {
      for (final height in [520.0, 640.0, 760.0, 900.0]) {
        final layout = _layout(ratio: ratio, height: height);
        final cell = layout.tile / layout.pixel;
        expect((cell - cell.roundToDouble()).abs(), lessThan(1e-9));
        expect(cell, inInclusiveRange(16, SceneLayout.maxCellPixels));
      }
    }
  });

  test('a tall screen gives the lot wider tiles, buses keep their size', () {
    final short = _layout(ratio: 2, height: 650, width: 390);
    final tall = _layout(ratio: 2, height: 712, width: 390);
    expect(tall.busTile, short.busTile);
    expect(tall.tile, greaterThan(short.tile));
  });

  test('the passenger floor wraps every column, railings on screen', () {
    for (final columns in [3, 8, 12]) {
      final layout = SceneLayout.fit(
        size: const Size(360, 640),
        pixelRatio: 3,
        lotWidth: 11,
        lotHeight: 11,
        columnCount: columns,
      );
      final floor = layout.zoneFloor;
      expect(floor.left, lessThanOrEqualTo(layout.zoneLeft));
      expect(
        floor.right,
        greaterThanOrEqualTo(layout.zoneLeft + layout.zoneWidth),
      );
      expect(floor.left, greaterThanOrEqualTo(0));
      expect(floor.right, lessThanOrEqualTo(layout.size.width));
      expect(floor.bottom, layout.curbY);
    }
  });

  test('passengers are never drawn bigger than lot tiles', () {
    for (final height in [520.0, 640.0, 900.0]) {
      final layout = _layout(height: height);
      expect(layout.zoneTile, lessThanOrEqualTo(layout.tile + 1e-9));
    }
  });

  test('everything fits the screen, top to bottom', () {
    for (final height in [520.0, 640.0, 760.0]) {
      final layout = _layout(height: height);
      expect(layout.zoneTop, greaterThanOrEqualTo(0));
      expect(layout.top, greaterThanOrEqualTo(0));
      expect(layout.curbY, lessThan(layout.stationTop + 0.001));
      expect(layout.lotTop, greaterThan(layout.roadTop));
      expect(layout.lotBottom + layout.ring, lessThanOrEqualTo(height + 1e-6));
      expect(layout.lotLeft - layout.ring, greaterThanOrEqualTo(0));
    }
  });

  test('the spare height goes above the scene first, so nothing is left '
      'empty under the ring road; the terminal always shows its doors', () {
    for (final height in [520.0, 640.0, 760.0, 1200.0]) {
      final layout = _layout(height: height);
      final under = height - (layout.lotBottom + layout.ring);
      final cap = SceneLayout.terminalSpareTiles * layout.zoneTile;
      expect(under, lessThanOrEqualTo(math.max(0, layout.top - cap) + 1e-6));
      expect(
        layout.doorstepY,
        greaterThanOrEqualTo(layout.zoneTile * 1.4 - 1e-9),
      );
      expect(
        layout.doorstepY,
        closeTo(layout.curbY - SceneLayout.visibleRows * layout.zoneTile, 1e-9),
        reason: 'the faded row stands in the doorways',
      );
    }
  });

  test('a tap finds the lot tile under it', () {
    final layout = _layout();
    final center = layout.tileCenter(4, 7);
    expect(layout.tileAt(center), (4, 7));
    expect(layout.tileAt(Offset(layout.lotLeft - 1, center.dy)), isNull);
    expect(layout.tileAt(Offset(center.dx, layout.roadTop)), isNull);
  });

  test('all 7 bay frames fit the screen, apart, left to right '
      '(roadmap 4.10)', () {
    for (final lotWidth in [6, 9, 11]) {
      final layout = SceneLayout.fit(
        size: const Size(360, 700),
        pixelRatio: 3,
        lotWidth: lotWidth,
        lotHeight: lotWidth,
        columnCount: 6,
      );
      final first = layout.bayFrame(0);
      final last = layout.bayFrame(Station.maxBays - 1);
      expect(first.left, greaterThanOrEqualTo(0), reason: '$lotWidth');
      expect(last.right, lessThanOrEqualTo(360), reason: '$lotWidth');
      for (var bay = 1; bay < Station.maxBays; bay++) {
        final gap = layout.bayFrame(bay).left - layout.bayFrame(bay - 1).right;
        expect(gap, greaterThan(layout.tile / 4));
      }
      expect(last.bottom, lessThanOrEqualTo(layout.stationBottom));
      expect(first.top, greaterThanOrEqualTo(layout.stationTop));
    }
  });

  test('parked buses hang from the top of their frame, the longest one '
      'inside it', () {
    final layout = _layout();
    final pixel = layout.tile / 16;
    final frame = layout.bayFrame(3);
    for (final length in [2, 3]) {
      final center = layout.parkCenter(3, length);
      final half = busPixelLength(length) * pixel / 2;
      expect(center.dx, closeTo(frame.center.dx, 1e-9));
      expect(center.dy - half, closeTo(frame.top + 3 * pixel, 1e-9));
      expect(
        center.dy + half,
        lessThanOrEqualTo(frame.bottom - 3 * pixel + 1e-9),
      );
    }
  });

  test('a road path rounds its corners and ends where it should', () {
    final track = PathTrack.through(const [
      Offset(0, 100),
      Offset(0, 0),
      Offset(100, 0),
    ], 20);
    expect(track.length, lessThan(200));
    expect(track.length, greaterThan(180));
    final end = track.poseAt(track.length);
    expect(end.center.dx, closeTo(100, 0.5));
    expect(track.poseAt(0).angle, closeTo(0, 1e-9), reason: 'facing up');
    expect(end.angle, closeTo(1.5708, 1e-3), reason: 'facing right');
  });
}
