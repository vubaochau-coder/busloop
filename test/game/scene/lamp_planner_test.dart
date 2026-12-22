import 'dart:ui';

import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/scene/lamp_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lamps stand only on free ground, and every level has some', () {
    for (final size in [const Size(360, 640), const Size(390, 844)]) {
      for (final lotWidth in [4, 6, 8, 11]) {
        for (final columns in [4, 8, 12]) {
          final l = SceneLayout.fit(
            size: size,
            pixelRatio: 3,
            lotWidth: lotWidth,
            lotHeight: lotWidth,
            columnCount: columns,
          );
          final lamps = LampPlanner(l).plan();
          final what = '$size lot $lotWidth, $columns columns';
          expect(lamps, isNotEmpty, reason: what);
          final half = l.ring / 2;
          final busy = [
            l.zoneFloor,
            Rect.fromLTRB(0, l.curbY, size.width, l.roadBottom),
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
            Rect.fromLTWH(
              l.lotLeft,
              l.lotTop,
              l.lotWidth * l.tile,
              l.lotHeight * l.tile,
            ),
          ];
          for (final lamp in lamps) {
            final body = Rect.fromCenter(
              center: lamp.at,
              width: 7 * lamp.pixel,
              height: 7 * lamp.pixel,
            );
            expect(Offset.zero & size, isNot(_misses(body)), reason: what);
            for (final rect in busy) {
              expect(rect.overlaps(body), isFalse, reason: '$what at $lamp');
            }
          }
        }
      }
    }
  });
}

Matcher _misses(Rect body) => predicate<Rect>(
  (screen) =>
      !screen.contains(body.topLeft) || !screen.contains(body.bottomRight),
  'does not hold the lamp',
);
