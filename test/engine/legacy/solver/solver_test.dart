import 'package:busloop/engine/legacy/generator/level_generator.dart';
import 'package:busloop/engine/legacy/level/level_spec.dart';
import 'package:busloop/engine/legacy/simulation/game_status.dart';
import 'package:busloop/engine/legacy/solver/solver.dart';
import 'package:test/test.dart';

import '../simulation/world_test_helpers.dart';

void main() {
  test('finds taps that win, and replaying them wins', () {
    final spec = const LevelGenerator().build(2, 0);
    final moves = Solver().solve(spec);
    expect(moves, isNotNull);
    expect(Solver.replay(spec, moves!).status, GameStatus.won);
  });

  test('gives the same answer every time', () {
    final spec = const LevelGenerator().build(3, 1);
    expect(Solver().solve(spec).toString(), Solver().solve(spec).toString());
  });

  test('gives up on a level that cannot be won', () {
    // One place on the loop and red must go first, but only blue is at the
    // curb and red sits behind it: the loop jams whatever the player does.
    final spec = LevelSpec(
      columns: [
        [...n(b, 4), ...n(r, 4)],
      ],
      lanes: [
        [r, b],
      ],
      capacity: 4,
      maxLoopBuses: 1,
    );
    expect(Solver().solve(spec), isNull);
  });
}
