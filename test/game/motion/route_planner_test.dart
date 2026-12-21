import 'dart:math' as math;
import 'dart:ui';

import 'package:busloop/engine/model/bus.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/station.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/path_track.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:flutter_test/flutter_test.dart';

SceneLayout _layout(int lotWidth) => SceneLayout.fit(
  size: const Size(390, 844),
  pixelRatio: 3,
  lotWidth: lotWidth,
  lotHeight: lotWidth,
  columnCount: 10,
);

Bus _bus(Heading heading) =>
    Bus(id: 1, x: 3, y: 3, length: 2, heading: heading, color: BusColor.red);

/// The largest turn, in radians, between two points a tenth of a tile
/// apart along [track]: a spin on the spot shows up as a big one.
double _sharpestTurn(PathTrack track, double tile) {
  var sharpest = 0.0;
  var before = track.poseAt(0).angle;
  for (var d = tile / 10; d <= track.length; d += tile / 10) {
    final angle = track.poseAt(d).angle;
    var turn = (angle - before).abs() % (2 * math.pi);
    if (turn > math.pi) turn = 2 * math.pi - turn;
    sharpest = math.max(sharpest, turn);
    before = angle;
  }
  return sharpest;
}

void main() {
  test('the ring L and R lanes line up with the first and last bays, '
      'clear of the lot and on screen', () {
    for (final lotWidth in [6, 7, 9, 10, 11]) {
      final l = _layout(lotWidth);
      expect(l.ringLeftX + l.ring / 2, lessThanOrEqualTo(l.lotLeft + 1e-9));
      final lotRight = l.lotLeft + lotWidth * l.tile;
      expect(l.ringRightX - l.ring / 2, greaterThanOrEqualTo(lotRight - 1e-9));
      expect(l.bayFrame(0).left, greaterThanOrEqualTo(0));
      expect(l.bayFrame(Station.maxBays - 1).right, lessThanOrEqualTo(390));
      expect(l.lotTop, closeTo(l.roadBottom + l.ring, 1e-9), reason: 'T lane');
    }
  });

  test('buses never spin: every turn is a smooth quarter', () {
    for (final lotWidth in [6, 9, 11]) {
      final l = _layout(lotWidth);
      final planner = RoutePlanner(l);
      for (final heading in Heading.values) {
        for (var bay = 0; bay < Station.maxBays; bay++) {
          final drive = planner.drive(_bus(heading));
          final end = drive.poseAt(drive.length).center;
          final enter = planner.enter(end, bay, 2);
          for (final track in [drive, enter]) {
            expect(
              _sharpestTurn(track, l.tile),
              lessThan(0.4),
              reason: '$lotWidth $heading bay $bay',
            );
          }
        }
      }
    }
  });

  test('one way round: T → R → B → L, up to the gate, then right along '
      'the road into the bay', () {
    final l = _layout(9);
    final planner = RoutePlanner(l);
    final up = planner.drive(_bus(Heading.up));
    var reachedRight = false;
    var reachedBottom = false;
    for (var d = 0.0; d <= up.length; d += l.tile / 4) {
      final at = up.poseAt(d).center;
      reachedRight |= at.dx > l.ringRightX - 1;
      reachedBottom |= reachedRight && at.dy > l.ringBottomY - 1;
      expect(at.dy, greaterThan(l.roadBottom), reason: 'off the road');
    }
    expect(reachedRight && reachedBottom, isTrue);
    final gate = up.poseAt(up.length);
    expect(gate.center, planner.gate(2));
    expect(gate.angle.abs(), lessThan(1e-6), reason: 'facing up');
    final enter = planner.enter(gate.center, 3, 2);
    var x = double.negativeInfinity;
    for (var d = 0.0; d <= enter.length; d += l.tile / 4) {
      final at = enter.poseAt(d).center;
      if (at.dy < l.roadBottom && at.dy > l.roadTop) {
        expect(at.dx, greaterThanOrEqualTo(x - 1e-6), reason: 'rightwards');
        x = at.dx;
      }
    }
    final left = planner.drive(_bus(Heading.left));
    expect(left.poseAt(left.length).center.dx, closeTo(l.bayX(0), 1e-6));
  });
}
