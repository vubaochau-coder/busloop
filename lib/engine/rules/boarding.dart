import '../model/bus_color.dart';
import '../model/column.dart';
import '../model/station.dart';
import 'board_event.dart';

/// Passengers getting on buses at the station (roadmap 4.3).
abstract final class Boarding {
  /// Boards passengers row by row: each sweep goes over the columns from
  /// left to right and lets the curb passenger of each column (one per
  /// column per sweep) get on the earliest-arrived bus of their color that
  /// still has a seat. Sweeps go on until nobody can get on. Full buses
  /// leave at once. Where a bus is parked never matters.
  static List<BoardEvent> run(List<Column> columns, Station station) {
    final events = <BoardEvent>[];
    var combo = 0;
    var boarded = true;
    while (boarded) {
      boarded = false;
      for (var column = 0; column < columns.length; column++) {
        final color = columns[column].curbPassenger?.color;
        final bay = color == null ? null : bayFor(station, color);
        if (bay == null) continue;
        boarded = true;
        combo = _board(columns, station, column, bay, events, combo);
      }
    }
    return events;
  }

  /// The bay of the earliest-arrived bus of [color] with a free seat.
  static int? bayFor(Station station, BusColor color) {
    int? best;
    var bestArrival = 0;
    for (var bay = 0; bay < station.bayCount; bay++) {
      final parked = station.bayAt(bay);
      if (parked == null || parked.isFull || parked.bus.color != color) {
        continue;
      }
      if (best == null || parked.arrival < bestArrival) {
        best = bay;
        bestArrival = parked.arrival;
      }
    }
    return best;
  }

  /// Whether some curb passenger could get on a parked bus.
  static bool canBoard(List<Column> columns, Station station) => columns.any(
    (column) =>
        column.curbPassenger != null &&
        bayFor(station, column.curbPassenger!.color) != null,
  );

  static int _board(
    List<Column> columns,
    Station station,
    int column,
    int bay,
    List<BoardEvent> events,
    int combo,
  ) {
    final parked = station.bayAt(bay)!;
    final passenger = columns[column].takeCurbPassenger();
    parked.passengerCount++;
    events.add(
      PassengerBoarded(
        busId: parked.bus.id,
        bay: bay,
        column: column,
        color: passenger.color,
        key: passenger.key,
        card: passenger.card,
      ),
    );
    if (!parked.isFull) return combo;
    station.clear(bay);
    events.add(BusLeft(busId: parked.bus.id, bay: bay, combo: combo + 1));
    return combo + 1;
  }
}
