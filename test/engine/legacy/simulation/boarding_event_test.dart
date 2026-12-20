import 'package:busloop/engine/legacy/simulation/game_status.dart';
import 'package:test/test.dart';

import 'world_test_helpers.dart';

void main() {
  test('boardings are not recorded unless asked', () {
    final world = worldOf(
      columns: [n(r, 4)],
      lanes: [
        [r],
      ],
    );
    world.tapLane(0);
    runUntil(world, () => world.status == GameStatus.won);
    expect(world.boardings, isEmpty);
  });

  test('every boarding is recorded with its bus and column', () {
    final world = worldOf(
      columns: [n(r, 2), n(b, 2), n(r, 2), n(b, 2)],
      lanes: [
        [r, b],
      ],
    )..recordBoardings = true;
    world.tapLane(0);
    world.tapLane(0);
    runUntil(world, () => world.status == GameStatus.won);
    expect(world.boardings, hasLength(8));
    final red = world.boardings.where((event) => event.busId == 0);
    expect(red.map((event) => event.column).toSet(), {0, 2});
    final blue = world.boardings.where((event) => event.busId == 1);
    expect(blue.map((event) => event.column).toSet(), {1, 3});
  });
}
