import 'dart:ui';

import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/game/scene/stage_drive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const size = Size(320, 196);

  StageDrive driven(BusSkin skin, double seconds) {
    final drive = StageDrive(skin)..resize(size);
    for (var t = 0.0; t < seconds; t += 1 / 60) {
      drive.advance(1 / 60);
    }
    return drive;
  }

  test('buses stay on the stage, apart from each other', () {
    final drive = StageDrive(BusSkin.city)..resize(size);
    for (var i = 0; i < 600; i++) {
      drive.advance(1 / 60);
      final a = drive.poseOf(0).center;
      final b = drive.poseOf(1).center;
      expect((Offset.zero & size).deflate(20).contains(a), isTrue);
      expect((a - b).distance, greaterThan(70));
    }
  });

  test('only the race car leaves dust and tire marks', () {
    final race = driven(BusSkin.raceCar, 5);
    expect(race.trails.puffs, isNotEmpty);
    expect(race.trails.marks, isNotEmpty);
    final rocket = driven(BusSkin.rocket, 5);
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

  test('a long pause moves the buses by one short step', () {
    final drive = StageDrive(BusSkin.city)..resize(size);
    final before = drive.poseOf(0).center;
    drive.advance(60);
    expect((drive.poseOf(0).center - before).distance, lessThan(10));
  });
}
