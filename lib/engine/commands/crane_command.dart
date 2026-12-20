import '../rules/board.dart';
import '../rules/board_status.dart';
import '../rules/tap_result.dart';

/// Booster Crane: lifts any bus in the lot straight to the station, over
/// the buses in its way (roadmap 4.7).
abstract final class CraneCommand {
  static bool canApply(Board board) =>
      board.status == BoardStatus.playing &&
      !board.lot.isEmpty &&
      !board.station.isFull;

  static TapResult apply(Board board, int busId) {
    final bus = board.lot.busById(busId);
    if (bus == null) {
      throw ArgumentError.value(busId, 'busId', 'not in the lot');
    }
    return board.sendToStation(bus, craned: true);
  }
}
