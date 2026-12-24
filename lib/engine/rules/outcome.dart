import '../model/column.dart';
import '../model/lot.dart';
import '../model/station.dart';
import 'board_status.dart';
import 'jam_cause.dart';
import 'boarding.dart';

/// Win and jam (roadmap 4.4).
abstract final class Outcome {
  /// Jammed when no bus can be sent to the station and nobody can get on
  /// (roadmap 4.4, 4.12): the station is full, or every bus that could
  /// drive out is locked.
  static BoardStatus of(List<Column> columns, Station station, Lot lot) {
    if (columns.every((column) => column.isEmpty)) return BoardStatus.won;
    if (cause(columns, station, lot) == null) return BoardStatus.playing;
    return BoardStatus.jammed;
  }

  /// Why the level is stuck, or null while some move is left.
  static JamCause? cause(List<Column> columns, Station station, Lot lot) {
    if (Boarding.canBoard(columns, station)) return null;
    if (station.isFull) return JamCause.stationFull;
    // Without locks and barriers a bus can always be sent while a bay is
    // empty.
    if (lot.tappableBuses.isNotEmpty) return null;
    if (lot.buses.any((bus) => bus.lock != null && lot.canLeave(bus))) {
      return JamCause.locked;
    }
    return lot.hasBarrier ? JamCause.barred : null;
  }
}
