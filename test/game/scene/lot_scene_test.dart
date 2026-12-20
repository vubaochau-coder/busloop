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

  test('buses start off one after the other', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    for (final busId in generated.solution.take(2)) {
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
    final [first, second, ...] = scene.buses;
    expect(
      second.launchAt - first.launchAt,
      greaterThanOrEqualTo(LotScene.launchGap - 1e-9),
    );
    expect(second.phase, BusPhase.waiting);
    expect(scene.waiting, hasLength(2));
  });

  test('passengers jump one at a time, only onto parked buses', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    for (final busId in generated.solution) {
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
    final starts = [for (final hop in scene.hops) hop.startAt];
    for (var i = 1; i < starts.length; i++) {
      expect(starts[i] - starts[i - 1], greaterThanOrEqualTo(0.11 - 1e-9));
    }
    for (final hop in scene.hops) {
      expect(hop.startAt, greaterThanOrEqualTo(hop.bus.arriveAt));
    }
  });

  test('a bus parks only after the bus before it in that bay has left', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    for (final busId in generated.solution) {
      scene.play((board.tapBus(busId) as TapAccepted).events);
    }
    final byBay = <int, List<double>>{};
    for (final bus in scene.buses) {
      final previous = byBay[bus.bay];
      if (previous != null) expect(bus.arriveAt, greaterThan(previous.last));
      byBay.putIfAbsent(bus.bay, () => []).add(bus.leaveEndAt ?? 1e9);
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
