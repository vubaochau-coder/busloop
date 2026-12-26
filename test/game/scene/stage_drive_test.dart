import 'dart:math' as math;
import 'dart:ui';

import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/game/scene/stage_drive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const size = Size(320, StageDrive.height);

  StageDrive driven(BusSkin skin, double seconds) {
    final drive = StageDrive(skin)..resize(size);
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      drive.advance(1 / 60);
    }
    return drive;
  }

  test('the bus rests, waits with its lights on, then drives off', () {
    const mover = StageDrive.mover;
    final home = mover.poseIn(StageDrive.lot, StageDrive.tile).center;
    final resting = driven(BusSkin.rocket, 0.5);
    expect(resting.started, isFalse);
    expect(resting.pose.center, home);
    final waiting = driven(BusSkin.rocket, 1.5);
    expect(waiting.started, isTrue);
    expect(waiting.driving, isFalse);
    expect(waiting.pose.center, home);
    final driving = driven(BusSkin.rocket, 3);
    expect(driving.driving, isTrue);
    expect(driving.pose.center.dx, greaterThan(home.dx));
  });

  for (final width in [200.0, 314.0, 344.0, 600.0]) {
    test('it takes two bends, leaves on the right and starts over '
        '($width wide)', () {
      final drive = StageDrive(BusSkin.city)
        ..resize(Size(width, StageDrive.height));
      final angles = <int>{};
      var left = false;
      var again = false;
      for (var i = 0; i < 60 * 12 && !again; i++) {
        drive.advance(1 / 60);
        angles.add((drive.pose.angle * 10).round());
        left |= drive.gone;
        again = left && !drive.started;
      }
      expect(angles, containsAll([0, 16]), reason: 'up, then right');
      expect(left, isTrue);
      expect(again, isTrue);
    });
  }

  test('only the race car leaves dust and tire marks', () {
    final race = driven(BusSkin.raceCar, 4);
    expect(race.trails.puffs, isNotEmpty);
    expect(race.trails.marks, isNotEmpty);
    final rocket = driven(BusSkin.rocket, 4);
    expect(rocket.trails.puffs, isEmpty);
    expect(rocket.trails.marks, isEmpty);
  });

  test('with the driving effects off the race car leaves nothing', () {
    final drive = StageDrive(BusSkin.raceCar, effects: false)..resize(size);
    for (var i = 0; i < 300; i++) {
      drive.advance(1 / 60);
    }
    expect(drive.trails.puffs, isEmpty);
    expect(drive.trails.marks, isEmpty);
  });

  test('on the stage each skin moves its body as in the lot', () {
    for (final skin in BusSkin.values) {
      for (final effects in [true, false]) {
        final drive = StageDrive(skin, effects: effects)..resize(size);
        var most = 0.0;
        final signals = <int>{};
        while (!drive.gone) {
          drive.advance(1 / 60);
          most = math.max(most, drive.pose.turnTo(drive.body).abs());
          signals.add(drive.signal);
        }
        expect(most > 0.01, effects, reason: '${skin.name} $effects');
        expect(signals, {0, -1, 1}, reason: 'a left and a right bend');
      }
    }
  });

  test('a long pause is one short step', () {
    final drive = driven(BusSkin.city, 3);
    final before = drive.pose.center;
    drive.advance(60);
    expect((drive.pose.center - before).distance, lessThan(10));
  });
}
