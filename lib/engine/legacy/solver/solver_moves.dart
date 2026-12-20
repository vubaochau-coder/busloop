import '../../model/bus_color.dart';
import '../simulation/game_status.dart';
import '../simulation/world.dart';

/// The moves the solver may make on a [World], and the order it tries them.
final class SolverMoves {
  const SolverMoves();

  /// The "wait until the board changes" choice, next to lane numbers.
  static const int wait = -1;

  /// Rows from the curb that count when scoring a lane.
  static const int _lookRows = 3;

  /// Whether a tap would be accepted now.
  bool canTap(World world) =>
      world.status == GameStatus.playing &&
      world.loopOccupancy < world.maxLoopBuses &&
      world.depot.busCount > 0;

  /// Steps [world] until a bus may be sent, or the level is over or past
  /// [tickBudget] (then it is marked jammed).
  void advanceToDecision(World world, int tickBudget) {
    while (world.status == GameStatus.playing && !canTap(world)) {
      if (world.tick >= tickBudget) {
        world.status = GameStatus.jammed;
        return;
      }
      world.step();
    }
  }

  /// Steps [world] until the loop frees a place, the colors at the curb
  /// change or the level ends. False when nothing changes within two laps
  /// of the loop (waiting longer is pointless), or past [tickBudget].
  bool waitForChange(World world, int tickBudget) {
    if (world.active.isEmpty) return false;
    final occupancy = world.loopOccupancy;
    final curb = _curbSignature(world);
    final lap = world.layout.perimeter ~/ world.config.busSpeed;
    final limit = world.tick + 2 * lap + world.config.jamTicks;
    while (world.status == GameStatus.playing) {
      if (world.tick >= tickBudget || world.tick >= limit) return false;
      world.step();
      if (world.loopOccupancy < occupancy) return true;
      if (_curbSignature(world) != curb) return true;
    }
    return true;
  }

  /// Lanes to tap, best first, with [wait] first when no lane is useful
  /// now and last otherwise.
  List<int> choices(World world) {
    final scored = <(int, int)>[];
    for (var lane = 0; lane < world.depot.lanes.length; lane++) {
      final bus = world.depot.front(lane);
      if (bus != null) scored.add((lane, _score(world, bus.color)));
    }
    scored.sort((a, b) => a.$2 != b.$2 ? b.$2 - a.$2 : a.$1 - b.$1);
    final lanes = [for (final entry in scored) entry.$1];
    if (world.active.isEmpty) return lanes;
    final useful = scored.isNotEmpty && scored.first.$2 > 0;
    return useful ? [...lanes, wait] : [wait, ...lanes];
  }

  /// How much sending a bus of [color] helps now: passengers of that color
  /// near the curb (nearer counts more), less for each bus of that color
  /// already out.
  int _score(World world, BusColor color) {
    var score = 0;
    for (final column in world.columns) {
      final passengers = column.passengers;
      for (var row = 0; row < _lookRows && row < passengers.length; row++) {
        if (passengers[row].color == color) score += _lookRows - row;
      }
    }
    final out = world.active.where((bus) => bus.color == color).length;
    return score - out * 2 * _lookRows;
  }

  static String _curbSignature(World world) => [
    for (final column in world.columns)
      column.isEmpty ? '-' : column.passengers.first.color.index,
  ].join();
}
