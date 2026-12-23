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
import 'package:busloop/game/scene/clear_way.dart';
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

/// Whether the game takes a tap now: the engine has a bay, and fewer buses
/// queue on the road than there are places (`LotGame.canSendNow`).
bool _canSend(Board board, LotScene scene) =>
    !board.station.isFull && scene.hasRoom;

/// Taps [busId] as soon as the game takes a tap (it refuses taps until
/// then).
void _tap(Board board, LotScene scene, int busId) {
  for (var i = 0; i < 60 * 60 && !_canSend(board, scene); i++) {
    scene.update(1 / 60);
  }
  expect(_canSend(board, scene), isTrue);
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

  test('of two buses tapped one after the other, both set off at once and '
      'the second follows the first in without stopping (roadmap 4.8)', () {
    // Level 25: the first bus faces up and drives along T to the opening,
    // the second faces right and follows it up R and along T.
    final level = const LevelGenerator().generate(25, 0)!.level;
    final board = Board.fromLevel(level);
    final scene = _scene(board);
    for (final bus in board.lot.freeBuses.take(2).toList()) {
      scene.play((board.tapBus(bus.id) as TapAccepted).events);
    }
    final [first, second, ...] = scene.buses;
    _run(scene, 0.5);
    expect(first.travelled, greaterThan(0));
    expect(second.travelled, greaterThan(0));
    for (var i = 0; i < 60 * 5 && second.phase != BusPhase.entering; i++) {
      scene.update(1 / 60);
      expect(second.speed, greaterThan(0), reason: 'never stops');
    }
    expect(second.phase, BusPhase.entering);
    expect(second.bay, greaterThan(first.bay));
    _settle(scene);
  });

  test('a bus tapped while every place is taken starts off at once and '
      'waits on the road for one (roadmap 4.8)', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    VisualBus? queued;
    for (final busId in generated.solution) {
      _tap(board, scene, busId);
      final last = scene.buses.last;
      final placed = scene.buses.where((bus) => bus.bay >= 0).length;
      if (placed == scene.bayCount && !last.craned) {
        queued = last;
        break;
      }
    }
    expect(queued, isNotNull, reason: 'the case is played');
    _run(scene, queued!.launchAt - scene.clock + 0.6);
    expect(queued.travelled, greaterThan(0));
    expect(queued.phase, anyOf(BusPhase.driving, BusPhase.atGate));
    _settle(scene);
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
      while (!_canSend(board, scene)) {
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

  test('buses turning in or driving off keep clear of each other: they may '
      'pass side by side on the two halves of the road, never touch', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    _tapAll(board, scene, generated.solution);
    final tile = scene.planner.layout.tile;
    BusBox box(VisualBus bus) => BusBox(
      scene.poseOf(bus),
      halfLength: busPixelLength(bus.bus.length) / 32 * tile,
      halfWidth: 15 / 32 * tile,
    );
    const moving = {BusPhase.entering, BusPhase.leaving};
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      scene.update(1 / 60);
      final active = scene.buses.where((bus) => moving.contains(bus.phase));
      for (final a in active) {
        for (final b in active) {
          if (identical(a, b)) continue;
          expect(box(a).overlaps(box(b)), isFalse, reason: '${scene.clock}');
        }
      }
    }
  });

  test('buses take places in the order tapped, the first in line the first '
      'place free; no more buses queue than there are places', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    final placed = <VisualBus>[];
    final sent = <VisualBus>[];
    void step() {
      final before = {for (final bus in scene.buses) bus: bus.bay};
      scene.update(1 / 60);
      for (final bus in scene.buses) {
        if (before[bus] == -1 && bus.bay >= 0) placed.add(bus);
      }
      final queued = scene.buses.where((bus) => bus.bay < 0);
      expect(queued.length, lessThanOrEqualTo(scene.bayCount));
    }

    var refused = false;
    for (final busId in generated.solution) {
      while (!_canSend(board, scene)) {
        if (!board.station.isFull) refused = true;
        step();
      }
      scene.play((board.tapBus(busId) as TapAccepted).events);
      sent.add(scene.buses.last);
    }
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      step();
    }
    expect(refused, isTrue, reason: 'a full queue is played');
    expect(placed, sent);
  });

  test('buses drive like traffic: tapped as fast as allowed, no two ever '
      'run into each other (a back may swing over a bus round a corner) '
      'and every level plays out (roadmap 4.8)', () {
    for (final levelNumber in [1, 6, 25, 80]) {
      var seed = 0;
      var level = const LevelGenerator().generate(levelNumber, seed);
      while (level == null) {
        level = const LevelGenerator().generate(levelNumber, ++seed);
      }
      final board = Board.fromLevel(level.level);
      final scene = _scene(board);
      final tile = scene.planner.layout.tile;
      const swing = ClearWay.swingTiles;
      BusBox box(VisualBus bus) => BusBox(
        scene.poseOf(bus),
        halfLength: (busPixelLength(bus.bus.length) / 32 - swing) * tile,
        halfWidth: (15 / 32 - swing) * tile,
      );
      void step() {
        scene.update(1 / 60);
        // A bus yet to move off its lot spot shows as one waiting there.
        final shown = [
          for (final bus in scene.buses)
            if (bus.phase != BusPhase.waiting &&
                bus.phase != BusPhase.lifting &&
                !(bus.phase == BusPhase.driving && bus.travelled == 0))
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
        for (var i = 0; i < 60 * 20 && !_canSend(board, scene); i++) {
          step();
        }
        expect(_canSend(board, scene), isTrue, reason: 'level $levelNumber');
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

  test('a bay opened breaks open on screen, over its place', () {
    final board = Board.fromLevel(generated.level);
    final scene = _scene(board);
    final before = scene.bayCount;
    scene.play(board.addBay());
    expect(scene.bayCount, before + 1);
    final unlock = scene.effects.unlocks.single;
    expect(unlock.frame, scene.planner.layout.bayFrame(before));
    _run(scene, 1);
    expect(scene.effects.unlocks, isEmpty);
  });
}
