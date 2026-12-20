import '../../model/bus_color.dart';
import '../simulation/game_status.dart';
import '../simulation/world.dart';

/// "Hốt Hàng Đáy": the first passenger of every column leaves the board and
/// the columns fall one tile (roadmap 4.7). Buses of a color left without
/// passengers then go home by the usual rule (roadmap 4.2). Also ends a jam.
final class ClearCurbCommand {
  const ClearCurbCommand();

  bool canApply(World world) =>
      world.status != GameStatus.won &&
      world.columns.any((column) => !column.isEmpty);

  /// Applies the booster; false (and nothing changes) when it cannot.
  bool apply(World world) {
    if (!canApply(world)) return false;
    for (final column in world.columns) {
      if (column.isEmpty) continue;
      final BusColor color = column.takeCurbPassenger().color;
      world.remaining[color] = world.remaining[color]! - 1;
    }
    world
      ..status = GameStatus.playing
      ..stuckTicks = 0;
    return true;
  }
}
