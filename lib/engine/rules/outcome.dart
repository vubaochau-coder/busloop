import '../model/column.dart';
import '../model/station.dart';
import 'board_status.dart';
import 'boarding.dart';

/// Win and jam (roadmap 4.4).
abstract final class Outcome {
  static BoardStatus of(List<Column> columns, Station station) {
    if (columns.every((column) => column.isEmpty)) return BoardStatus.won;
    if (!station.isFull) return BoardStatus.playing;
    for (var bay = 0; bay < station.bayCount; bay++) {
      if (Boarding.columnFor(columns, station, bay) >= 0) {
        return BoardStatus.playing;
      }
    }
    return BoardStatus.jammed;
  }
}
