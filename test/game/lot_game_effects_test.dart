import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/game/lot_game.dart';
import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('turning the bus effects off clears dust and tire marks at once', () {
    final made = LevelGenerator().generate(28, 1)!;
    var on = true;
    final game = LotGame(
      level: made.level,
      skinOf: () => BusSkin.raceCar,
      effectsOf: () => on,
    )..onGameResize(Vector2(360, 640));
    final bus = game.board.lot.busById(made.solution.first)!;
    game.tapAt(game.scene.planner.lotPose(bus).center);
    void run(int frames) {
      for (var i = 0; i < frames; i++) {
        game.update(1 / 60);
      }
    }

    run(30);
    expect(game.scene.trails.puffs, isNotEmpty);
    on = false;
    run(1);
    expect(game.scene.trails.puffs, isEmpty);
    expect(game.scene.trails.marks, isEmpty);
    run(60);
    expect(game.scene.trails.puffs, isEmpty);
    on = true;
    run(1);
    expect(game.scene.trails.marks, isEmpty, reason: 'no jump mark');
  });
}
