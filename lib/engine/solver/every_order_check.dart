import '../level/level_spec.dart';
import '../simulation/game_status.dart';
import '../simulation/sim_config.dart';
import '../simulation/world.dart';
import 'solver_moves.dart';

/// Plays a level in every order of lanes, tapping as soon as the loop has a
/// free place, as a player tapping at random would. Used for level 1, which
/// must be won whatever the order (roadmap 9).
final class EveryOrderCheck {
  const EveryOrderCheck({this.tickBudget = 60 * 60 * 20});

  final int tickBudget;

  /// The number of orders tried and how many of them did not win.
  ({int orders, int losses}) run(
    LevelSpec spec, {
    SimConfig config = const SimConfig(),
  }) {
    var orders = 0;
    var losses = 0;
    void visit(World world) {
      const SolverMoves().advanceToDecision(world, tickBudget);
      if (world.status != GameStatus.playing) {
        orders++;
        if (world.status != GameStatus.won) losses++;
        return;
      }
      for (var lane = 0; lane < world.depot.lanes.length; lane++) {
        if (world.depot.front(lane) == null) continue;
        visit(world.copy()..tapLane(lane));
      }
    }

    visit(World.fromSpec(spec, config: config));
    return (orders: orders, losses: losses);
  }
}
