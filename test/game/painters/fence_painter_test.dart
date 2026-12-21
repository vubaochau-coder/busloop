import 'dart:ui';

import 'package:busloop/engine/model/bus.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/station.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/painters/fence_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buses cross the fence only through its opening, at the L lane', () {
    for (final lotWidth in [6, 9, 11]) {
      final l = SceneLayout.fit(
        size: const Size(390, 844),
        pixelRatio: 3,
        lotWidth: lotWidth,
        lotHeight: lotWidth,
        columnCount: 10,
      );
      final (left, right) = FencePainter(l).opening;
      expect((left + right) / 2, closeTo(l.ringLeftX, 1e-9));
      expect(right - left, closeTo(l.ring, 1e-9));
      final planner = RoutePlanner(l);
      for (final heading in Heading.values) {
        final bus = Bus(
          id: 1,
          x: 2,
          y: 2,
          length: 2,
          heading: heading,
          color: BusColor.red,
        );
        for (var bay = 0; bay < Station.maxBays; bay++) {
          final drive = planner.drive(bus);
          final end = drive.poseAt(drive.length).center;
          final enter = planner.enter(end, bay, bus.length);
          Offset at(double d) => d <= drive.length
              ? drive.poseAt(d).center
              : enter.poseAt(d - drive.length).center;
          var crossings = 0;
          var before = at(0);
          for (var d = 1.0; d <= drive.length + enter.length; d += 1) {
            final now = at(d);
            final side = (before.dy - l.roadBottom) * (now.dy - l.roadBottom);
            if (side <= 0 && before.dy != now.dy) {
              crossings++;
              expect(now.dx, inInclusiveRange(left, right));
            }
            before = now;
          }
          expect(crossings, 1, reason: '$heading to bay $bay');
        }
      }
    }
  });
}
