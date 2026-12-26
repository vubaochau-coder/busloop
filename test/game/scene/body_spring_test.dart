import 'dart:math' as math;

import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/scene/body_spring.dart';
import 'package:busloop/game/scene/skin_trails.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const up = Pose(Offset(100, 100), 0);

  /// [spring] after [seconds] of turning at [turn].
  void run(
    BodySpring spring,
    BusSkin skin,
    double seconds, {
    double turn = 0,
    bool backing = false,
    bool onRoad = true,
    void Function()? each,
  }) {
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      spring.advance(
        skin,
        1 / 60,
        turn: turn,
        backing: backing,
        onRoad: onRoad,
      );
      each?.call();
    }
  }

  Pose bodyOf(BodySpring spring, BusSkin skin) => spring.bodyAt(up, skin, 3, 1);

  for (final skin in BusSkin.values) {
    test('${skin.name}: at rest it is drawn right on its way', () {
      final body = bodyOf(BodySpring(), skin);
      expect(body.angle, 0);
      expect((body.center - up.center).distance, closeTo(0, 1e-9));
      expect(body.scale, 1);
    });

    test('${skin.name}: it comes to rest again after a bend', () {
      final spring = BodySpring();
      run(spring, skin, 0.3, turn: 6);
      expect(spring.swing.abs(), greaterThan(0.01));
      run(spring, skin, 3, onRoad: false);
      expect(spring.swing, closeTo(0, 1e-3));
      expect(spring.lift, closeTo(0, 1e-3));
    });

    test('${skin.name}: it never swings far off its way', () {
      final spring = BodySpring();
      for (final backing in [false, true]) {
        run(
          spring,
          skin,
          2,
          turn: 1000,
          backing: backing,
          each: () {
            final body = bodyOf(spring, skin);
            expect(up.turnTo(body).abs(), lessThan(0.7));
            expect((body.center - up.center).distance, lessThan(8));
          },
        );
      }
    });
  }

  test('the city bus leans out of a right turn and rocks back past it', () {
    final spring = BodySpring();
    run(spring, BusSkin.city, 0.5, turn: 6);
    expect(bodyOf(spring, BusSkin.city).center.dx, lessThan(100));
    var least = 1.0;
    run(
      spring,
      BusSkin.city,
      1,
      each: () => least = math.min(least, spring.swing),
    );
    expect(least, lessThan(-0.01));
  });

  test('the race car noses into a right turn, its tail slides out', () {
    final spring = BodySpring();
    run(spring, BusSkin.raceCar, 0.4, turn: 6);
    final body = bodyOf(spring, BusSkin.raceCar);
    expect(body.angle, greaterThan(BodySpring.driftSwing));
    double off(double y) =>
        (SkinTrails.at(body, 0, y, 1) - SkinTrails.at(up, 0, y, 1)).distance;
    expect(off(20), greaterThan(off(-20) * 1.5));
  });

  test('the race car swings harder backing out than on the road', () {
    double after({required bool backing}) {
      final spring = BodySpring();
      run(spring, BusSkin.raceCar, 1, turn: 3, backing: backing);
      return spring.swing;
    }

    expect(after(backing: true), greaterThan(after(backing: false) * 2));
  });

  test('the rocket lags behind its turn and lifts off to back out', () {
    final road = BodySpring();
    run(road, BusSkin.rocket, 0.4, turn: 6);
    expect(bodyOf(road, BusSkin.rocket).angle, lessThan(-0.1));
    final straight = BodySpring();
    run(straight, BusSkin.rocket, 1);
    final backing = BodySpring();
    run(backing, BusSkin.rocket, 1, backing: true);
    expect(straight.lift, inExclusiveRange(0, 0.3));
    expect(backing.lift, greaterThan(0.9));
    expect(bodyOf(backing, BusSkin.rocket).scale, greaterThan(1.1));
  });
}
