import '../level/level_spec.dart';
import '../model/bus.dart';
import '../model/column.dart';
import '../model/lot.dart';
import '../model/parked_bus.dart';
import '../model/passenger.dart';
import '../model/station.dart';
import 'board_event.dart';
import 'board_status.dart';
import 'boarding.dart';
import 'outcome.dart';
import 'tap_result.dart';

/// The state of one level being played, and the commands that change it
/// (roadmap 4). Every command finishes all its consequences before it
/// returns: the engine has no time (roadmap 3.4).
final class Board {
  Board._({
    required this.lot,
    required this.columns,
    required this.station,
    required this.seed,
  });

  factory Board.fromLevel(LevelSpec level) {
    final problems = level.problems();
    if (problems.isNotEmpty) {
      throw ArgumentError.value(problems.join('; '), 'level', 'invalid level');
    }
    return Board._(
      lot: Lot(width: level.width, height: level.height, buses: level.buses),
      columns: [
        for (final colors in level.columns)
          Column([for (final color in colors) Passenger(color)]),
      ],
      station: Station(
        bayCount: level.bayCount,
        columnCount: level.columns.length,
      ),
      seed: level.seed,
    );
  }

  final Lot lot;

  /// Passenger columns, left to right.
  final List<Column> columns;
  final Station station;

  /// Seed of the level, for the Recolor booster.
  final int seed;

  /// Buses sent to the station so far (taps that moved a bus).
  int moves = 0;

  /// Whether the +1 Bay booster was used (once per level).
  bool extraBayUsed = false;

  /// Times the Recolor booster was used, to seed the next one.
  int recolorCount = 0;

  int _nextArrival = 0;

  BoardStatus get status => Outcome.of(columns, station);

  int get passengerCount =>
      columns.fold(0, (sum, column) => sum + column.length);

  /// The player tapped the bus [busId] in the lot (roadmap 4.2).
  TapResult tapBus(int busId) {
    final bus = lot.busById(busId);
    if (bus == null) {
      throw ArgumentError.value(busId, 'busId', 'not in the lot');
    }
    final blocker = lot.blockerOf(bus);
    if (blocker != null) return TapBlocked(blocker);
    return sendToStation(bus);
  }

  /// Moves [bus] from the lot to the leftmost empty bay and lets passengers
  /// board. The Crane booster calls this with [craned], ignoring blockers.
  TapResult sendToStation(Bus bus, {bool craned = false}) {
    final bay = station.firstEmptyBay;
    if (bay == null) return const TapStationFull();
    lot.remove(bus);
    station.park(bay, ParkedBus(bus: bus, arrival: _nextArrival++));
    moves++;
    return TapAccepted([
      BusParked(bus: bus, bay: bay, craned: craned),
      ...Boarding.run(columns, station),
    ]);
  }

  /// Adds a bay to the station (booster +1 Bay, revive).
  List<BoardEvent> addBay() {
    station.addBay();
    return [BayAdded(station.bayCount), ...Boarding.run(columns, station)];
  }

  /// An independent copy, for the generator to try moves.
  Board copy() =>
      Board._(
          lot: lot.copy(),
          columns: [for (final column in columns) column.copy()],
          station: station.copy(),
          seed: seed,
        )
        ..moves = moves
        ..extraBayUsed = extraBayUsed
        ..recolorCount = recolorCount
        .._nextArrival = _nextArrival;
}
