import 'dart:ui';

import 'package:busloop/engine/generator/generated_level.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/engine/rules/board_event.dart';
import 'package:busloop/engine/rules/board_status.dart';
import 'package:busloop/engine/rules/tap_result.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/motion/route_planner.dart';
import 'package:busloop/game/scene/lot_scene.dart';
import 'package:flutter_test/flutter_test.dart';

/// Barriers on screen (roadmap 4.12): a barrier stays shut until its card
/// has flown from the bus its holder got on, then lifts.
void main() {
  LotScene sceneOf(Board board) => LotScene(
    board: board,
    planner: RoutePlanner(
      SceneLayout.fit(
        size: const Size(390, 712),
        pixelRatio: 2,
        lotWidth: board.lot.width,
        lotHeight: board.lot.height,
        columnCount: board.columns.length,
      ),
    ),
  );

  GeneratedLevel barred() {
    for (var seed = 0; ; seed++) {
      final generated = const LevelGenerator().generate(40, seed);
      if (generated != null && generated.level.barriers.isNotEmpty) {
        return generated;
      }
    }
  }

  void settle(LotScene scene) {
    for (var i = 0; i < 60 * 60 && !scene.isSettled; i++) {
      scene.update(1 / 60);
    }
    expect(scene.isSettled, isTrue);
  }

  test('a barrier stays shut on screen until its card arrives', () {
    final generated = barred();
    final board = Board.fromLevel(generated.level);
    final scene = sceneOf(board);
    final lock = generated.level.barriers.single.lock;
    expect(scene.barriers.barriers.keys, [lock]);
    expect(
      scene.barriers.cards.expand((column) => column).whereType<Object>(),
      hasLength(1),
    );
    var opened = 0;
    for (final busId in generated.solution) {
      for (var i = 0; i < 60 * 60; i++) {
        if (!board.station.isFull && scene.hasRoom) break;
        scene.update(1 / 60);
      }
      final events = (board.tapBus(busId) as TapAccepted).events;
      scene.play(events);
      if (events.any((event) => event is BarrierOpened)) {
        opened++;
        // The engine opened it; the screen waits for the card.
        expect(board.lot.barriers, isEmpty);
        expect(scene.barriers.liftOf(lock, scene.clock), 0);
        settle(scene);
        expect(scene.barriers.liftOf(lock, scene.clock), 1);
      }
    }
    settle(scene);
    expect(opened, 1);
    expect(board.status, BoardStatus.won);
    expect(scene.barriers.flights, isEmpty);
  });
}
