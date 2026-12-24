import '../rules/board.dart';
import '../rules/board_event.dart';
import '../rules/board_status.dart';
import '../rules/jam_cause.dart';

/// Tapping a locked bay opens it until the end of the level, up to
/// [Board.lockedBays] a level, revives included (roadmap 4.10). Clears a
/// jam of a full station; a jam of locked buses or barriers has free bays
/// already (roadmap 4.12).
abstract final class OpenBayCommand {
  static bool canApply(Board board) =>
      board.station.canAddBay &&
      board.status != BoardStatus.won &&
      (board.jamCause ?? JamCause.stationFull) == JamCause.stationFull;

  static List<BoardEvent> apply(Board board) {
    if (!canApply(board)) throw StateError('no locked bay to open');
    return board.addBay();
  }
}
