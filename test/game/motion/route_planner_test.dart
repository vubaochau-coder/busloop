import 'dart:math' as math;
import 'dart:ui';

import 'package:busloop/engine/model/bus.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/station.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/path_track.dart';
import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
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
      expect(
        l.lotTop,
        closeTo(l.roadBottom + SceneLayout.tLaneTiles * l.tile, 1e-9),
        reason: 'T lane',
      );
    }
  });

  test('buses never spin: every turn is a smooth quarter', () {
    for (final lotWidth in [6, 9, 11]) {
      final l = _layout(lotWidth);
      final planner = RoutePlanner(l);
      for (final heading in Heading.values) {
        for (var bay = 0; bay < Station.maxBays; bay++) {
          final drive = planner.drive(_bus(heading));
          final end = drive.poseAt(drive.length);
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

  test('a bus facing up in a column near the L lane never spins round, nor '
      'between its way out and its way in', () {
    for (final lotWidth in [6, 9, 11]) {
      final l = _layout(lotWidth);
      final planner = RoutePlanner(l);
      for (final length in [2, 3]) {
        for (var x = 0; x < 4; x++) {
          for (var y = 0; y < 3; y++) {
            final bus = Bus(
              id: 1,
              x: x,
              y: y,
              length: length,
              heading: Heading.up,
              color: BusColor.red,
            );
            final reason = '$lotWidth: $length long at $x, $y';
            final drive = planner.drive(bus);
            final end = drive.poseAt(drive.length);
            final enter = planner.enter(end, 2, length);
            final joint = enter.poseAt(0).angle - end.angle;
            expect(math.cos(joint), greaterThan(0.99), reason: reason);
            for (final track in [drive, enter]) {
              expect(
                _sharpestTurn(track, l.tile),
                lessThan(0.6),
                reason: reason,
              );
            }
            final nose = end.center.dx - busPixelLength(length) / 32 * l.tile;
            if (end.angle != 0) {
              expect(
                nose,
                greaterThanOrEqualTo(l.ringLeftX + l.ring / 2 - 1e-6),
                reason: '$reason waits clear of the L lane',
              );
            }
          }
        }
      }
    }
  });

  test('the shortest way out: down and left to the gate on L; up, and right '
      'up R, onto T to wait facing left just right of L; then on, through '
      'the opening and right along the road into the bay', () {
    final l = _layout(9);
    final planner = RoutePlanner(l);
    for (final heading in [Heading.down, Heading.left]) {
      final drive = planner.drive(_bus(heading));
      final gate = drive.poseAt(drive.length);
      expect(gate.center, planner.gate(2), reason: '$heading');
      expect(gate.angle.abs(), lessThan(1e-6), reason: 'facing up');
      for (var d = 0.0; d <= drive.length; d += l.tile / 4) {
        final at = drive.poseAt(d).center;
        expect(at.dx, lessThan(l.ringRightX - l.tile), reason: 'not via R');
      }
    }
    for (final heading in [Heading.up, Heading.right]) {
      final drive = planner.drive(_bus(heading));
      final hold = drive.poseAt(drive.length);
      expect(
        (hold.center - planner.hold(2)).distance,
        lessThan(1e-6),
        reason: '$heading',
      );
      expect(hold.angle, closeTo(-math.pi / 2, 1e-6), reason: 'facing left');
      expect(hold.center.dy, lessThan(l.lotTop), reason: 'on T');
      expect(hold.center.dy, greaterThan(l.roadBottom), reason: 'on T');
      final enter = planner.enter(hold, 3, 2);
      var x = double.infinity;
      var leftOnT = false;
      for (var d = 0.0; d <= enter.length; d += l.tile / 4) {
        final at = enter.poseAt(d).center;
        expect(at.dy, lessThan(l.ringBottomY - l.tile), reason: 'not via B');
        if ((at.dy - l.ringTopY).abs() < 1) {
          expect(at.dx, lessThanOrEqualTo(x + 1e-6), reason: 'leftwards');
          x = at.dx;
          leftOnT |= at.dx < l.ringLeftX + l.tile;
        }
      }
      expect(leftOnT, isTrue, reason: '$heading reaches the opening');
    }
    final gate = Pose(planner.gate(2), 0);
    final enter = planner.enter(gate, 3, 2);
    var x = double.negativeInfinity;
    for (var d = 0.0; d <= enter.length; d += l.tile / 4) {
      final at = enter.poseAt(d).center;
      if (at.dy < l.roadBottom && at.dy > l.roadTop) {
        expect(at.dx, greaterThanOrEqualTo(x - 1e-6), reason: 'rightwards');
        x = at.dx;
      }
    }
  });
}
