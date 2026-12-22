import 'dart:ui';

import 'package:busloop/engine/difficulty/solution_check.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/math/rng.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/lot_cue.dart';
import 'package:busloop/game/motion/bus_box.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/scene/bus_phase.dart';
import 'package:busloop/game/scene/lot_scene.dart';
import 'package:busloop/game/scene/visual_bus.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

LotScene _scene(Board board, {List<LotCue>? cues}) => LotScene(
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
  onCue: cues?.add,
);

void _run(LotScene scene, double seconds) {
  for (var t = 0.0; t < seconds; t += 1 / 60) {
    scene.update(1 / 60);
  }
}

void _settle(LotScene scene) {
  for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
    scene.update(1 / 60);
  }
  expect(scene.isSettled, isTrue);
}

/// Taps [busId] as soon as the screen shows a bay place free, as the game
/// does (it refuses taps until then).
void _tap(Board board, LotScene scene, int busId) {
  for (var i = 0; i < 60 * 60 && !scene.hasFreePlace; i++) {
    scene.update(1 / 60);
  }
  expect(scene.hasFreePlace, isTrue);
  scene.play((board.tapBus(busId) as TapAccepted).events);
}

/// Taps the whole reference solution, each bus as soon as allowed.
void _tapAll(Board board, LotScene scene, List<int> solution) {
  for (final busId in solution) {
    _tap(board, scene, busId);
  }
}

List<List<Object>> _engineColumns(Board board) => [
  for (final column in board.columns)
    [for (final passenger in column.passengers) passenger.color],
];

/// Taps the reference solution until a bus is sent to a bay that a bus
/// before it still holds on screen.
void _playUntilReuse(Board board, LotScene scene) {
  final generated = const LevelGenerator().generate(6, 0)!;
  for (final busId in generated.solution) {
    _tap(board, scene, busId);
    if (_reuseWatch(scene)) return;
    _run(scene, 0.05);
  }
  fail('no bay reused');
}

/// Whether the last bus shares its bay with a bus still standing in it.
bool _reuseWatch(LotScene scene) {
  final last = scene.buses.last;
  return scene.buses.any(
    (bus) =>
        !identical(bus, last) &&
        bus.bay == last.bay &&
        bus.phase == BusPhase.parked,
  );
}

void main() {
  final generated = const LevelGenerator().generate(6, 0)!;

  test('replaying a winning level ends with everyone seated', () {
    final board = Board.fromLevel(generated.level);
    final cues = <LotCue>[];
    final scene = _scene(board, cues: cues);
    _tapAll(board, scene, generated.solution);
    expect(board.status, BoardStatus.won);
    expect(scene.isSettled, isFalse, reason: 'the screen lags behind');
    _settle(scene);
    expect(scene.passengersLeft, 0);
    expect(scene.buses, isEmpty);
    expect(
      cues.where((cue) => cue == LotCue.board),
      hasLength(generated.level.passengerCount),
    );
    expect(
      cues.where((cue) => cue == LotCue.busFull),
      hasLength(generated.level.buses.length),
    );
  });

  test('once settled, the screen shows what the engine holds', () {
    final rng = Rng(3);
    for (var play = 0; play < 5; play++) {
      final board = Board.fromLevel(generated.level);
      final scene = _scene(board);
      while (board.status == BoardStatus.playing) {
        final free = board.lot.freeBuses;
        final result = board.tapBus(free[rng.nextInt(free.length)].id);
        if (result is TapAccepted) scene.play(result.events);
        _settle(scene);
        expect(scene.columns, _engineColumns(board));
        final parked = {for (final bus in scene.buses) bus.bay: bus.bus.id};
        final station = board.station.bays;
        expect(parked, {
          for (var bay = 0; bay < station.length; bay++)
            if (station[bay] != null) bay: station[bay]!.bus.id,
        });
        for (final bus in scene.buses) {
          expect(bus.seats, station[bus.bay]!.passengerCount);
        }
      }
    }
  });

  test('a tapped bus starts off at once, the next one a moment later', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    for (final busId in generated.solution.take(2)) {
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
    final [first, second, ...] = scene.buses;
    expect(first.launchAt, 0);
    expect(second.launchAt, closeTo(LotScene.launchGap, 1e-9));
    expect(scene.waiting, hasLength(2));
    _run(scene, LotScene.launchGap + 0.05);
    // Off at once: towards the gate, or (facing up or right, roadmap 4.8)
    // the whole way at once when the road is clear.
    const off = [BusPhase.driving, BusPhase.atGate, BusPhase.entering];
    expect(first.phase, isIn(off));
    expect(second.phase, isIn(off));
  });

  test('a bus tapped right after another follows it along the road like '
      'traffic, not waiting for it to park (roadmap 4.8)', () {
    // Level 25: the first bus turns in from T, the second from R comes up
    // behind it along T while it is still on its way into its bay.
    final level = const LevelGenerator().generate(25, 0)!.level;
    final board = Board.fromLevel(level);
    final scene = _scene(board);
    for (final bus in board.lot.freeBuses.take(2).toList()) {
      scene.play((board.tapBus(bus.id) as TapAccepted).events);
    }
    final [first, second, ...] = scene.buses;
    expect(first.bay, isNot(second.bay));
    _run(scene, 1);
    expect(first.phase, BusPhase.entering);
    expect(second.phase, BusPhase.entering);
    _settle(scene);
  });

  test('a bus sent to a busy bay starts off at once and waits at the gate', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    _playUntilReuse(board, scene);
    final reused = scene.buses.last;
    _run(scene, reused.launchAt - scene.clock + 0.6);
    expect(reused.phase, anyOf(BusPhase.driving, BusPhase.atGate));
  });

  test('passengers jump one at a time, only onto parked buses', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    final starts = <double>[];
    void step() {
      final before = {for (final hop in scene.hops) hop: hop.started};
      scene.update(1 / 60);
      for (final hop in scene.hops.where((hop) => hop.started)) {
        if (before[hop] ?? false) continue;
        starts.add(hop.startedAt!);
        expect(hop.bus.phase, BusPhase.parked);
      }
    }

    for (final busId in generated.solution) {
      while (!scene.hasFreePlace) {
        step();
      }
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      step();
    }
    expect(starts, hasLength(generated.level.passengerCount));
    for (var i = 1; i < starts.length; i++) {
      expect(starts[i] - starts[i - 1], greaterThanOrEqualTo(0.11 - 1e-9));
    }
  });

  test('a bus turns into its bay only once the bus before has backed out', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    _tapAll(board, scene, generated.solution);
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      scene.update(1 / 60);
      for (final bay in {for (final bus in scene.buses) bus.bay}) {
        final inBay = scene.buses.where(
          (bus) =>
              bus.bay == bay &&
              (bus.phase == BusPhase.entering ||
                  bus.phase == BusPhase.parked ||
                  bus.phase == BusPhase.lifting),
        );
        expect(inBay.length, lessThanOrEqualTo(1), reason: 'bay $bay');
      }
    }
    expect(scene.isSettled, isTrue);
  });

  test('buses turning in or driving off keep clear of each other', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    _tapAll(board, scene, generated.solution);
    final tile = scene.planner.layout.tile;
    const moving = {BusPhase.entering, BusPhase.leaving};
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      scene.update(1 / 60);
      final active = scene.buses.where((bus) => moving.contains(bus.phase));
      for (final a in active) {
        for (final b in active) {
          if (identical(a, b)) continue;
          final gap =
              (scene.poseOf(a).center - scene.poseOf(b).center).distance;
          expect(gap, greaterThan(tile * 1.2));
        }
      }
    }
  });

  test('while the screen shows every bay taken, no bus may leave the lot, '
      'and no two buses head for one place', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    const coming = {
      BusPhase.waiting,
      BusPhase.driving,
      BusPhase.atGate,
      BusPhase.entering,
      BusPhase.lifting,
    };
    var refusedWhileEngineFree = false;
    for (final busId in generated.solution) {
      if (!scene.hasFreePlace && !board.station.isFull) {
        refusedWhileEngineFree = true;
      }
      _tap(board, scene, busId);
      for (var bay = 0; bay < scene.bayCount; bay++) {
        final heading = scene.buses.where(
          (bus) => bus.bay == bay && coming.contains(bus.phase),
        );
        expect(heading.length, lessThanOrEqualTo(1), reason: 'bay $bay');
      }
    }
    expect(refusedWhileEngineFree, isTrue, reason: 'the case is played');
    _settle(scene);
  });

  test('buses drive like traffic: tapped as fast as allowed, no two ever '
      'overlap and every level plays out (roadmap 4.8)', () {
    for (final levelNumber in [1, 6, 25, 80]) {
      var seed = 0;
      var level = const LevelGenerator().generate(levelNumber, seed);
      while (level == null) {
        level = const LevelGenerator().generate(levelNumber, ++seed);
      }
      final board = Board.fromLevel(level.level);
      final scene = _scene(board);
      final tile = scene.planner.layout.tile;
      BusBox box(VisualBus bus) => BusBox(
        scene.poseOf(bus),
        halfLength: busPixelLength(bus.bus.length) / 32 * tile - 1,
        halfWidth: 15 / 32 * tile - 1,
      );
      void step() {
        scene.update(1 / 60);
        final shown = [
          for (final bus in scene.buses)
            if (bus.phase != BusPhase.waiting && bus.phase != BusPhase.lifting)
              bus,
        ];
        for (var i = 0; i < shown.length; i++) {
          for (var j = i + 1; j < shown.length; j++) {
            expect(
              box(shown[i]).overlaps(box(shown[j])),
              isFalse,
              reason:
                  'level $levelNumber at ${scene.clock}: '
                  '${shown[i].bus.id} ${shown[i].bus.heading} ${shown[i].phase} '
                  '${scene.poseOf(shown[i]).center} / '
                  '${shown[j].bus.id} ${shown[j].bus.heading} ${shown[j].phase} '
                  '${scene.poseOf(shown[j]).center}',
            );
          }
        }
      }

      final rng = Rng(levelNumber);
      while (board.status == BoardStatus.playing) {
        for (var i = 0; i < 60 * 20 && !scene.hasFreePlace; i++) {
          step();
        }
        expect(scene.hasFreePlace, isTrue, reason: 'level $levelNumber');
        final free = board.lot.freeBuses;
        final result = board.tapBus(free[rng.nextInt(free.length)].id);
        if (result is TapAccepted) scene.play(result.events);
        step();
      }
      for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
        step();
      }
      expect(scene.isSettled, isTrue, reason: 'level $levelNumber');
    }
  });

  test('an opened bay leaves parked buses where they are (roadmap 4.10)', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    final stays = board.lot.freeBuses.firstWhere((bus) {
      final events = (board.copy().tapBus(bus.id) as TapAccepted).events;
      return events.whereType<BusLeft>().isEmpty;
    });
    scene.play((board.tapBus(stays.id) as TapAccepted).events);
    _settle(scene);
    final before = scene.poseOf(scene.buses.first).center.dx;
    scene.play(board.addBay());
    expect(scene.bayCount, board.station.bayCount);
    _run(scene, 1);
    expect(scene.poseOf(scene.buses.first).center.dx, closeTo(before, 1e-6));
  });

  test('a bus squashes once it parks, and again as each passenger lands '
      'with a pop', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    final busId = generated.solution.first;
    _tap(board, scene, busId);
    final bus = scene.buses.single;
    var parkedAt = -1.0;
    var pops = 0;
    var squashedParked = false;
    for (var i = 0; i < 60 * 20 && bus.seats == 0; i++) {
      scene.update(1 / 60);
      if (parkedAt < 0 && bus.phase == BusPhase.parked) parkedAt = scene.clock;
      pops = scene.effects.pops.length;
    }
    expect(parkedAt, greaterThan(0));
    for (var t = 0.0; t < 0.4; t += 1 / 60) {
      squashedParked |= scene.effects.squashOf(busId, parkedAt + t) != 0;
    }
    expect(squashedParked, isTrue);
    expect(pops, 1, reason: 'one ring for the first passenger');
    expect(scene.effects.bounces.where((p) => p.busId == busId), isNotEmpty);
    _run(scene, 2);
    expect(scene.effects.pops, isEmpty, reason: 'rings fade out');
  });

  test('the generated level is winnable (sanity)', () {
    expect(
      const SolutionCheck().wins(generated.level, generated.solution),
      isTrue,
    );
  });
}
