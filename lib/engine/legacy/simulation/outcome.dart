import '../../model/bus_color.dart';
import '../model/bus_state.dart';
import 'game_status.dart';
import 'world.dart';

/// Sends buses home and decides win or jam (roadmap 4.2, 4.6).
final class Outcome {
  const Outcome();

  void apply(World world) {
    _sendHome(world);
    if (world.columns.every((column) => column.isEmpty)) {
      world.status = GameStatus.won;
      return;
    }
    world.stuckTicks = isStuck(world) ? world.stuckTicks + 1 : 0;
    if (world.stuckTicks >= world.config.jamTicks) {
      world.status = GameStatus.jammed;
    }
  }

  /// Full buses, and buses whose color has no passenger left, leave the
  /// loop; waiting buses of such colors leave the depot.
  void _sendHome(World world) {
    for (final bus in world.active) {
      if (bus.state != BusState.looping) continue;
      if (bus.isFull || world.remaining[bus.color] == 0) {
        bus.state = BusState.leaving;
      }
    }
    final exhausted = {
      for (final color in BusColor.values)
        if (world.remaining[color] == 0) color,
    };
    world.depot.dismiss(exhausted);
  }

  /// The loop is full, nothing is moving towards a change (no column
  /// falling, no bus leaving), and no bus on its way or on the loop matches
  /// a passenger at a curb.
  bool isStuck(World world) {
    if (world.loopOccupancy < world.maxLoopBuses) return false;
    if (world.columns.any((column) => column.isFalling)) return false;
    final occupying = world.active.where((bus) => bus.state.occupiesLoop);
    if (occupying.any((bus) => bus.state == BusState.leaving)) return false;
    final curbColors = {
      for (final column in world.columns)
        if (!column.isEmpty) column.passengers.first.color,
    };
    return !occupying.any((bus) => curbColors.contains(bus.color));
  }
}
