import '../rules/board.dart';
import '../rules/board_event.dart';
import '../rules/board_status.dart';

/// Revive after a jam: one more bay until the end of the level, as many
/// times as the player pays for, up to the bay limit (roadmap 4.6).
abstract final class ReviveCommand {
  static bool canApply(Board board) =>
      board.status == BoardStatus.jammed && board.station.canAddBay;

  static List<BoardEvent> apply(Board board) {
    if (!canApply(board)) throw StateError('revive needs a jam and room');
    return board.addBay();
  }
}
