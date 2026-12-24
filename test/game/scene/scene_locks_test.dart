import 'dart:ui';

import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/scene/lot_scene.dart';
import 'package:flutter_test/flutter_test.dart';

/// Locks on screen (roadmap 4.12): a lock stays drawn until its key has
/// flown from the bus its holder got on.
void main() {
  LotScene sceneOf(Board board) => LotScene(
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

  void settle(LotScene scene) {
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      scene.update(1 / 60);
    }
    expect(scene.isSettled, isTrue);
  }

  test('the lock stays on screen until its key flies to it', () {
    final generated = const LevelGenerator().generate(35, 0)!;
    final board = Board.fromLevel(generated.level);
    final scene = sceneOf(board);
    final locked = board.lot.buses.where((bus) => bus.lock != null);
    expect(scene.locks.shown.keys, locked.map((bus) => bus.id));
    expect(
      scene.locks.keys.expand((column) => column).whereType<Object>(),
      hasLength(generated.level.keys.length),
    );
    var unlocks = 0;
    for (final busId in generated.solution) {
      for (var i = 0; i < 60 * 60; i++) {
        if (!board.station.isFull && scene.hasRoom) break;
        scene.update(1 / 60);
      }
      final events = (board.tapBus(busId) as TapAccepted).events;
      scene.play(events);
      for (final unlocked in events.whereType<BusUnlocked>()) {
        unlocks++;
        // The engine opened it; the screen waits for the key.
        expect(board.lot.busById(unlocked.bus.id)!.lock, isNull);
        expect(scene.locks.shown, contains(unlocked.bus.id));
        settle(scene);
        expect(scene.locks.shown, isNot(contains(unlocked.bus.id)));
      }
    }
    settle(scene);
    expect(unlocks, generated.level.keys.length);
    expect(board.status, BoardStatus.won);
    expect(scene.locks.shown, isEmpty);
    expect(scene.locks.flights, isEmpty);
  });
}
