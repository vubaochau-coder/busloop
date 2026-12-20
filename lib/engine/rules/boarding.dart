import '../model/bus_color.dart';
import '../model/column.dart';
import '../model/station.dart';
import 'board_event.dart';

/// Passengers getting on buses at the station (roadmap 4.3).
abstract final class Boarding {
  /// Boards passengers one at a time until nobody else can get on. Each
  /// time, the earliest-arrived bus with a same-color passenger on a curb
  /// takes the one in the column nearest its anchor column (left wins a
  /// tie). Full buses leave at once.
  static List<BoardEvent> run(List<Column> columns, Station station) {
    final events = <BoardEvent>[];
    var combo = 0;
    while (true) {
      final pick = _pick(columns, station);
      if (pick == null) return events;
      final (bay, column) = pick;
      final parked = station.bayAt(bay)!;
      final passenger = columns[column].takeCurbPassenger();
      parked.passengerCount++;
      events.add(
        PassengerBoarded(
          busId: parked.bus.id,
          bay: bay,
          column: column,
          color: passenger.color,
        ),
      );
      if (parked.isFull) {
        station.clear(bay);
        events.add(BusLeft(busId: parked.bus.id, bay: bay, combo: ++combo));
      }
    }
  }

  /// The column whose curb passenger the bus in [bay] would take, or -1.
  static int columnFor(List<Column> columns, Station station, int bay) {
    final parked = station.bayAt(bay);
    if (parked == null || parked.isFull) return -1;
    return nearestColumn(columns, parked.bus.color, station.anchorColumn(bay));
  }

  /// The column nearest [anchor] with a [color] passenger on its curb; the
  /// left one on a tie, -1 when there is none.
  static int nearestColumn(List<Column> columns, BusColor color, int anchor) {
    var best = -1;
    var bestDistance = 0;
    for (var c = 0; c < columns.length; c++) {
      if (columns[c].curbPassenger?.color != color) continue;
      final distance = (c - anchor).abs();
      if (best < 0 || distance < bestDistance) {
        best = c;
        bestDistance = distance;
      }
    }
    return best;
  }

  static (int, int)? _pick(List<Column> columns, Station station) {
    (int, int)? pick;
    var pickArrival = 0;
    for (var bay = 0; bay < station.bayCount; bay++) {
      final column = columnFor(columns, station, bay);
      if (column < 0) continue;
      final arrival = station.bayAt(bay)!.arrival;
      if (pick == null || arrival < pickArrival) {
        pick = (bay, column);
        pickArrival = arrival;
      }
    }
    return pick;
  }
}
