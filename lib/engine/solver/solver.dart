import '../level/level_spec.dart';
import '../simulation/game_status.dart';
import '../simulation/sim_config.dart';
import '../simulation/world.dart';
import 'solver_moves.dart';
import 'tap_move.dart';

/// Looks for one way to win a level without boosters (roadmap 8.4), by
/// playing it in the engine itself.
///
/// A depth-first search over decisions: whenever a bus may be sent, either
/// tap one of the lanes or wait until the board changes. The most promising
/// choices are tried first (see [SolverMoves]). Limits are counted in search
/// nodes and ticks, never in time, so the answer is the same on every
/// machine (roadmap 3.4).
final class Solver {
  Solver({this.nodeBudget = 3000, this.tickBudget = 60 * 60 * 20});

  /// Most search nodes (decisions) tried before giving up.
  final int nodeBudget;

  /// Most ticks a single play may last.
  final int tickBudget;

  int _nodes = 0;

  /// Search nodes used by the last [solve].
  int get nodesUsed => _nodes;

  /// Taps that win [spec], or `null` if none was found within the budget.
  List<TapMove>? solve(LevelSpec spec, {SimConfig config = const SimConfig()}) {
    _nodes = 0;
    return _search(World.fromSpec(spec, config: config), const []);
  }

  /// Plays [moves] on [spec] and returns the final state (for checks).
  static World replay(
    LevelSpec spec,
    List<TapMove> moves, {
    SimConfig config = const SimConfig(),
    int tickBudget = 60 * 60 * 20,
  }) {
    final world = World.fromSpec(spec, config: config);
    var next = 0;
    while (world.status == GameStatus.playing && world.tick < tickBudget) {
      while (next < moves.length && moves[next].tick == world.tick) {
        world.tapLane(moves[next++].lane);
      }
      world.step();
    }
    return world;
  }

  List<TapMove>? _search(World world, List<TapMove> moves) {
    if (++_nodes > nodeBudget) return null;
    const SolverMoves().advanceToDecision(world, tickBudget);
    if (world.status == GameStatus.won) return moves;
    if (world.status != GameStatus.playing) return null;
    for (final lane in const SolverMoves().choices(world)) {
      if (_nodes > nodeBudget) return null;
      final next = world.copy();
      final nextMoves = List.of(moves);
      if (lane == SolverMoves.wait) {
        if (!const SolverMoves().waitForChange(next, tickBudget)) continue;
      } else {
        nextMoves.add(TapMove(next.tick, lane));
        next.tapLane(lane);
      }
      final found = _search(next, nextMoves);
      if (found != null) return found;
    }
    return null;
  }
}
