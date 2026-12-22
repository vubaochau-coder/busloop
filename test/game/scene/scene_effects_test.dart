import 'dart:math' as math;
import 'dart:ui';

import 'package:busloop/game/scene/scene_effects.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  SceneEffects effects() => SceneEffects(random: math.Random(1));

  test('a bounce squashes the bus, then springs back to rest', () {
    final scene = effects()..bounce(7, 1);
    expect(scene.squashOf(7, 1), 0);
    expect(scene.squashOf(7, 1.05), greaterThan(0), reason: 'wider first');
    final values = [
      for (var t = 1.0; t < 1.32; t += 0.01) scene.squashOf(7, t),
    ];
    expect(values.any((v) => v < 0), isTrue, reason: 'then longer');
    for (final v in values) {
      expect(v.abs(), lessThanOrEqualTo(SceneEffects.squashDepth));
    }
    expect(scene.squashOf(7, 1.4), 0);
    expect(scene.squashOf(8, 1.05), 0, reason: 'only that bus');
  });

  test('parking squashes softer than a tap; pops and bounces fade', () {
    final scene = effects()..parked(3, 0);
    final tap = effects()..bounce(3, 0);
    expect(scene.squashOf(3, 0.05), lessThan(tap.squashOf(3, 0.05)));
    scene.pop(const Offset(10, 10), const Color(0xFFFF0000), 8, 0);
    expect(scene.pops.single.size, 8);
    scene.update(0.3, 0.3, 100);
    expect(scene.pops, isEmpty);
    expect(scene.bounces, isEmpty);
  });

  test('clear drops every effect', () {
    final scene = effects()
      ..bounce(1, 0)
      ..pop(Offset.zero, const Color(0xFFFFFFFF), 4, 0)
      ..blocked(1, 2, 0);
    scene.clear();
    expect(scene.bounces, isEmpty);
    expect(scene.pops, isEmpty);
    expect(scene.shakes, isEmpty);
  });
}
