import '../rules/board.dart';
import '../rules/board_event.dart';
import '../rules/board_status.dart';

/// Booster +1 Bay: one more bay until the end of the level, once per level
/// (roadmap 4.7). Clears a jam.
abstract final class ExtraBayCommand {
  static bool canApply(Board board) =>
      !board.extraBayUsed &&
      board.station.canAddBay &&
      board.status != BoardStatus.won;

  static List<BoardEvent> apply(Board board) {
    if (!canApply(board)) throw StateError('+1 Bay cannot be used now');
    board.extraBayUsed = true;
    return board.addBay();
  }
}
