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
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/scene/bus_phase.dart';
import 'package:busloop/game/scene/lot_scene.dart';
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

List<List<Object>> _engineColumns(Board board) => [
  for (final column in board.columns)
    [for (final passenger in column.passengers) passenger.color],
];

/// Taps the reference solution until a bus is sent to a bay that a bus
/// before it still holds on screen.
void _playUntilReuse(Board board, LotScene scene) {
  final generated = const LevelGenerator().generate(6, 0)!;
  for (final busId in generated.solution) {
    scene.play((board.tapBus(busId) as TapAccepted).events);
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
        bus.phase != BusPhase.leaving,
  );
}

void main() {
  final generated = const LevelGenerator().generate(6, 0)!;

  test('replaying a winning level ends with everyone seated', () {
    final board = Board.fromLevel(generated.level);
    final cues = <LotCue>[];
    final scene = _scene(board, cues: cues);
    for (final busId in generated.solution) {
      final result = board.tapBus(busId) as TapAccepted;
      scene.play(result.events);
      _run(scene, 0.15);
    }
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
    expect(first.phase, BusPhase.driving);
    expect(second.phase, BusPhase.driving);
  });

  test('a bus sent to a busy bay starts off at once and waits at the gate', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    _playUntilReuse(board, scene);
    final reused = scene.buses.last;
    _run(scene, LotScene.launchGap + 0.05);
    expect(reused.phase, anyOf(BusPhase.driving, BusPhase.atGate));
  });

  test('passengers jump one at a time, only onto parked buses', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    for (final busId in generated.solution) {
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
    final starts = <double>[];
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      final before = {for (final hop in scene.hops) hop: hop.started};
      scene.update(1 / 60);
      for (final hop in scene.hops.where((hop) => hop.started)) {
        if (before[hop] ?? false) continue;
        starts.add(hop.startedAt!);
        expect(hop.bus.phase, BusPhase.parked);
      }
    }
    expect(starts, hasLength(generated.level.passengerCount));
    for (var i = 1; i < starts.length; i++) {
      expect(starts[i] - starts[i - 1], greaterThanOrEqualTo(0.11 - 1e-9));
    }
  });

  test('a bus turns into its bay only once the bus before has backed out', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    for (final busId in generated.solution) {
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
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
    for (final busId in generated.solution) {
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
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

  test('an added bay moves the bays apart, then they settle', () {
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
    expect(scene.poseOf(scene.buses.first).center.dx, closeTo(before, 1e-6));
    _run(scene, 1);
    expect(
      scene.poseOf(scene.buses.first).center.dx,
      isNot(closeTo(before, 1)),
    );
  });

  test('the generated level is winnable (sanity)', () {
    expect(
      const SolutionCheck().wins(generated.level, generated.solution),
      isTrue,
    );
  });
}
