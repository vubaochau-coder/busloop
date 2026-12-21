import '../rules/board.dart';
import '../rules/board_event.dart';
import '../rules/board_status.dart';

/// Revive after a jam: opens a locked bay until the end of the level, as
/// many times as the player pays for while one is left (roadmap 4.6,
/// 4.10).
abstract final class ReviveCommand {
  static bool canApply(Board board) =>
      board.status == BoardStatus.jammed && board.station.canAddBay;

  static List<BoardEvent> apply(Board board) {
    if (!canApply(board)) throw StateError('revive needs a jam and room');
    return board.addBay();
  }
}
