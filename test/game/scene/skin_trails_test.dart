import 'dart:math' as math;
import 'dart:ui';

import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/scene/bus_phase.dart';
import 'package:busloop/game/scene/dust_puff.dart';
import 'package:busloop/game/scene/lot_scene.dart';
import 'package:busloop/game/scene/skid_mark.dart';
import 'package:busloop/game/scene/skin_trails.dart';
import 'package:flutter_test/flutter_test.dart';

/// A level with its first bus of the solution just tapped.
LotScene _tapped() {
  final made = LevelGenerator().generate(28, 1)!;
  final board = Board.fromLevel(made.level);
  final scene = LotScene(
    board: board,
    planner: RoutePlanner(
      SceneLayout.fit(
        size: const Size(360, 640),
        pixelRatio: 3,
        lotWidth: board.lot.width,
        lotHeight: board.lot.height,
        columnCount: board.columns.length,
      ),
    ),
  );
  final result = board.tapBus(made.solution.first);
  scene.play((result as TapAccepted).events);
  return scene;
}

void main() {
  const dt = 1 / 60;

  /// Plays [seconds] with [skin]; [each] sees every frame.
  void run(
    LotScene scene,
    BusSkin skin,
    double seconds, {
    void Function()? each,
  }) {
    for (var t = 0.0; t < seconds; t += dt) {
      scene.update(dt);
      scene.moveSkin(skin, dt, effects: true);
      each?.call();
    }
  }

  test('a race car leaves dust and tire marks; other skins do not', () {
    for (final skin in BusSkin.values) {
      final scene = _tapped();
      var puffs = 0;
      var marks = 0;
      run(
        scene,
        skin,
        6,
        each: () {
          puffs = math.max(puffs, scene.trails.puffs.length);
          marks = math.max(marks, scene.trails.marks.length);
        },
      );
      expect(puffs > 0, skin == BusSkin.raceCar, reason: skin.name);
      expect(marks > 0, skin == BusSkin.raceCar, reason: skin.name);
    }
  });

  test('tire marks are left on bends only', () {
    final scene = _tapped();
    run(
      scene,
      BusSkin.raceCar,
      0.25,
      each: () {
        final bus = scene.buses.single;
        if (scene.poseOf(bus).angle == bus.from.angle) {
          expect(scene.trails.marks, isEmpty, reason: 'still straight on');
        }
      },
    );
  });

  test('a tire mark stays, fades over its last second, gone after 3', () {
    final mark = SkidMark(Offset.zero, const Offset(1, 0), 10);
    expect(mark.strengthAt(10), 1);
    expect(mark.strengthAt(12), 1);
    expect(mark.strengthAt(12.5), closeTo(0.5, 1e-9));
    expect(mark.strengthAt(13), 0);
  });

  test('marks and dust go away once no race car moves', () {
    final scene = _tapped();
    scene.trails.marks.add(
      SkidMark(Offset.zero, const Offset(1, 0), scene.clock),
    );
    scene.trails.puffs.add(
      DustPuff(position: Offset.zero, velocity: Offset.zero, size: 2),
    );
    run(scene, BusSkin.city, DustPuff.seconds + 0.05);
    expect(scene.trails.puffs, isEmpty);
    expect(scene.trails.marks, hasLength(1));
    run(scene, BusSkin.city, SkidMark.seconds);
    expect(scene.trails.marks, isEmpty);
  });

  test('marks never pile up beyond the limit', () {
    final scene = _tapped();
    for (var i = 0; i < SkinTrails.maxMarks + 50; i++) {
      scene.trails.marks.add(
        SkidMark(Offset.zero, Offset(i.toDouble(), 0), scene.clock),
      );
    }
    scene.trails.update(scene, BusSkin.city, dt);
    expect(scene.trails.marks, hasLength(SkinTrails.maxMarks));
    expect(scene.trails.marks.first.to.dx, 50, reason: 'oldest go first');
  });

  test('a bus thrusts while it drives, not standing in its bay', () {
    final scene = _tapped();
    final bus = scene.buses.single;
    expect(SkinTrails.thrusting(bus, scene.clock), isFalse);
    run(scene, BusSkin.rocket, 0.3);
    expect(bus.phase, BusPhase.driving);
    expect(SkinTrails.thrusting(bus, scene.clock), isTrue);
    for (var i = 0; i < 600 && bus.phase != BusPhase.parked; i++) {
      scene.update(dt);
    }
    expect(bus.phase, BusPhase.parked);
    expect(SkinTrails.thrusting(bus, scene.clock), isFalse);
    expect(SkinTrails.onRoad(bus.phase), isFalse);
  });

  test('a bus backing out does not thrust until it drives off', () {
    final scene = _tapped();
    final bus = scene.buses.single
      ..phase = BusPhase.leaving
      ..phaseAt = 0;
    const turned = RoutePlanner.leaveSeconds * RoutePlanner.backingShare;
    expect(SkinTrails.thrusting(bus, turned - 0.01), isFalse);
    expect(SkinTrails.thrusting(bus, turned + 0.01), isTrue);
    expect(SkinTrails.backing(bus, turned - 0.01), isTrue);
    expect(SkinTrails.backing(bus, turned + 0.01), isFalse);
  });

  test('a bus turns at the rate its picture does', () {
    final scene = _tapped();
    final bus = scene.buses.single;
    var turned = 0.0;
    var seen = 0.0;
    var most = 0.0;
    expect(scene.turnOf(bus), 0);
    for (var i = 0; i < 900 && bus.phase != BusPhase.parked; i++) {
      final (phase, last) = (bus.phase, scene.poseOf(bus));
      scene.update(dt);
      if (bus.phase != phase) continue;
      turned += scene.turnOf(bus) * dt;
      seen += last.turnTo(scene.poseOf(bus));
      expect(turned, closeTo(seen, 0.3));
      most = math.max(most, seen.abs());
    }
    expect(bus.phase, BusPhase.parked);
    expect(scene.turnOf(bus), 0, reason: 'standing');
    expect(most, greaterThan(1), reason: 'it took a bend');
    bus
      ..phase = BusPhase.leaving
      ..phaseAt = scene.clock - 0.3;
    expect(scene.turnOf(bus), greaterThan(0), reason: 'nose to the right');
  });

  test('the bodies move for show only: traffic drives the same', () {
    final plain = _tapped();
    final shown = _tapped();
    final (a, b) = (plain.buses.single, shown.buses.single);
    var most = 0.0;
    for (var t = 0.0; t < 6; t += dt) {
      plain.update(dt);
      shown
        ..update(dt)
        ..moveSkin(BusSkin.raceCar, dt, effects: true);
      final pose = shown.poseOf(b);
      expect(pose.center, plain.poseOf(a).center);
      expect(pose.angle, plain.poseOf(a).angle);
      final body = shown.sway.bodyOf(shown, b, BusSkin.raceCar);
      most = math.max(most, pose.turnTo(body).abs());
    }
    expect(most, greaterThan(0.1), reason: 'it drifted');
  });

  test('without the effects a bus is drawn right on its way', () {
    final scene = _tapped();
    final bus = scene.buses.single;
    run(scene, BusSkin.rocket, 0.6);
    Pose body() => scene.sway.bodyOf(scene, bus, BusSkin.rocket);
    expect(body().scale, greaterThan(1));
    scene.moveSkin(BusSkin.rocket, dt, effects: false);
    expect(body().scale, 1);
    expect(body().angle, scene.poseOf(bus).angle);
  });

  test('points on a bus turn with it', () {
    const up = Pose(Offset(100, 100), 0);
    expect(SkinTrails.at(up, 0, 10, 2), const Offset(100, 120));
    final right = SkinTrails.at(
      const Pose(Offset(100, 100), math.pi / 2),
      0,
      10,
      2,
    );
    expect(right.dx, closeTo(80, 1e-9), reason: 'its back is to the left');
    expect(right.dy, closeTo(100, 1e-9));
  });
}
