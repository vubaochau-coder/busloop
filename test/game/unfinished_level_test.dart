import 'package:busloop/engine/level/level_spec.dart';
import 'package:busloop/engine/model/barrier.dart';
import 'package:busloop/engine/model/card_spot.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/lock_kind.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:busloop/game/lot_game.dart';
import 'package:busloop/game/scene/bus_phase.dart';
import 'package:busloop/game/scene/lot_scene.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engine/lot_test_helpers.dart';

/// The game of a level left before its end (roadmap 3.3).
void main() {
  // Red stays with free seats: a blue passenger stands in the way.
  final waiting = level(
    buses: [
      bus(1, 0, 0, 2, Heading.up, red),
      bus(2, 1, 0, 2, Heading.up, blue),
    ],
    columns: [
      [red, blue, red, red, red],
      [blue, blue, blue],
    ],
    bayCount: 4,
  );

  void run(LotGame game) {
    for (var i = 0; i < 60 * 20 && !game.isSettled; i++) {
      game.update(1 / 60);
    }
    game.update(1 / 60);
  }

  test('a bus waiting in its bay is there, and fills up later', () {
    final board = Board.fromLevel(waiting)..tapBus(1);
    var ended = 0;
    final game = LotGame(level: waiting, board: board, taps: 1)
      ..onSettled = (() => ended++)
      ..onGameResize(Vector2(390, 700));
    final parked = game.scene.buses.single;
    expect((parked.bus.id, parked.bay, parked.seats), (1, 0, 1));
    expect(parked.phase, BusPhase.parked);
    run(game);
    expect(ended, 0, reason: 'nothing to look at yet');
    game.play((board.tapBus(2) as TapAccepted).events);
    run(game);
    expect(game.scene.buses, isEmpty);
    expect(game.scene.passengersLeft, 0);
    expect(board.status, BoardStatus.won);
    expect(ended, 1);
  });

  test('left while the last bus drove off: the win shows', () {
    final board = Board.fromLevel(waiting)
      ..tapBus(1)
      ..tapBus(2);
    var ended = 0;
    final game = LotGame(level: waiting, board: board)
      ..onSettled = () => ended++;
    run(game);
    expect(ended, 1);
  });

  test('a barrier opened before stands lifted, a restart shuts it', () {
    final barred = LevelSpec(
      width: 4,
      height: 4,
      buses: waiting.buses,
      columns: waiting.columns,
      bayCount: 4,
      barriers: const [
        Barrier(x: 1, y: 0, side: Heading.up, lock: LockKind.gold),
      ],
      cards: const [CardSpot(column: 0, row: 0, lock: LockKind.gold)],
    );
    final game = LotGame(
      level: barred,
      board: Board.fromLevel(barred)..tapBus(1),
    );
    expect(game.scene.barriers.liftOf(LockKind.gold, 0), 1);
    game.restart();
    expect(game.scene.barriers.liftOf(LockKind.gold, 0), 0);
    expect(game.board.moves, 0);
  });

  test('Premium bought meanwhile opens the VIP bay', () {
    final board = Board.fromLevel(waiting)..tapBus(1);
    final game = LotGame(level: waiting, board: board, vip: true);
    expect(game.board.vip, isTrue);
    expect(game.scene.bayCount, 5);
  });
}
