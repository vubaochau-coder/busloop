import '../level/level_spec.dart';
import '../rules/board.dart';
import '../rules/board_status.dart';
import '../rules/tap_result.dart';

/// Replays a tap order in the engine (roadmap 8.4), without boosters.
final class SolutionCheck {
  const SolutionCheck();

  /// Whether tapping the buses of [taps] in order wins [level].
  bool wins(LevelSpec level, List<int> taps) {
    final board = Board.fromLevel(level);
    for (final busId in taps) {
      if (board.status != BoardStatus.playing) return false;
      if (board.lot.busById(busId) == null) return false;
      if (board.tapBus(busId) is! TapAccepted) return false;
    }
    return board.status == BoardStatus.won;
  }
}
