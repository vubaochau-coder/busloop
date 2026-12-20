import 'dart:ui';

import 'package:busloop/engine/model/station.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/path_track.dart';
import 'package:flutter_test/flutter_test.dart';

SceneLayout _layout({double ratio = 3, double height = 640}) => SceneLayout.fit(
  size: Size(360, height),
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
        for (final size in [layout.tile, layout.zoneTile]) {
          final steps = size * ratio / 16;
          final whole = (steps - steps.roundToDouble()).abs() < 1e-9;
          final costly = steps.floor() < steps * (1 - SceneLayout.maxSnapLoss);
          expect(whole || costly, isTrue, reason: '$ratio $height');
        }
      }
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

  test('a tap finds the lot tile under it', () {
    final layout = _layout();
    final center = layout.tileCenter(4, 7);
    expect(layout.tileAt(center), (4, 7));
    expect(layout.tileAt(Offset(layout.lotLeft - 1, center.dy)), isNull);
    expect(layout.tileAt(Offset(center.dx, layout.roadTop)), isNull);
  });

  test('each bay is drawn under its anchor column', () {
    final layout = _layout();
    for (var bays = 4; bays <= Station.maxBays; bays++) {
      final station = Station(bayCount: bays, columnCount: 12);
      for (var bay = 0; bay < bays; bay++) {
        final x = layout.bayX(bay, bays);
        final column = ((x - layout.zoneLeft) / layout.zoneTile + 1e-9).floor();
        expect(column, station.anchorColumn(bay), reason: '$bay of $bays');
      }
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
