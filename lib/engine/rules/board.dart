import '../level/level_spec.dart';
import '../model/bus.dart';
import '../model/card_spot.dart';
import '../model/column.dart';
import '../model/key_spot.dart';
import '../model/lock_kind.dart';
import '../model/lot.dart';
import '../model/parked_bus.dart';
import '../model/passenger.dart';
import '../model/station.dart';
import 'board_event.dart';
import 'board_status.dart';
import 'boarding.dart';
import 'jam_cause.dart';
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
    required this.baseBays,
    required this.vip,
  });

  /// Bays a level can open beyond its own, by tapping a locked bay or by
  /// a revive (roadmap 4.10).
  static const int lockedBays = 2;

  /// [vip]: the player owns the VIP bay, one more bay from the start.
  factory Board.fromLevel(LevelSpec level, {bool vip = false}) {
    final problems = level.problems();
    if (problems.isNotEmpty) {
      throw ArgumentError.value(problems.join('; '), 'level', 'invalid level');
    }
    return Board._(
      lot: Lot(
        width: level.width,
        height: level.height,
        buses: level.buses,
        barriers: level.barriers,
      ),
      columns: _columnsOf(level),
      station: Station(
        bayCount: level.bayCount + (vip ? 1 : 0),
        limit: _limitOf(level.bayCount, vip),
      ),
      seed: level.seed,
      baseBays: level.bayCount,
      vip: vip,
    );
  }

  /// A board in the middle of a level, as it was left.
  factory Board.restored({
    required Lot lot,
    required List<Column> columns,
    required Station station,
    required int seed,
    required int baseBays,
    required bool vip,
    required int moves,
    required int recolorCount,
    required int nextArrival,
  }) =>
      Board._(
          lot: lot,
          columns: columns,
          station: station,
          seed: seed,
          baseBays: baseBays,
          vip: vip,
        )
        ..moves = moves
        ..recolorCount = recolorCount
        .._nextArrival = nextArrival;

  /// The passengers of [level], keys and cards in hand (roadmap 4.12).
  static List<Column> _columnsOf(LevelSpec level) => [
    for (var column = 0; column < level.columns.length; column++)
      Column([
        for (var row = 0; row < level.columns[column].length; row++)
          Passenger(
            level.columns[column][row],
            key: _keyAt(level.keys, column, row),
            card: _cardAt(level.cards, column, row),
          ),
      ]),
  ];

  static LockKind? _keyAt(List<KeySpot> keys, int column, int row) {
    for (final spot in keys) {
      if (spot.column == column && spot.row == row) return spot.lock;
    }
    return null;
  }

  static LockKind? _cardAt(List<CardSpot> cards, int column, int row) {
    for (final spot in cards) {
      if (spot.column == column && spot.row == row) return spot.lock;
    }
    return null;
  }

  static int _limitOf(int baseBays, bool vip) {
    final limit = baseBays + lockedBays + (vip ? 1 : 0);
    return limit > Station.maxBays ? Station.maxBays : limit;
  }

  final Lot lot;

  /// Passenger columns, left to right.
  final List<Column> columns;
  final Station station;

  /// Seed of the level, for the Recolor booster.
  final int seed;

  /// Buses sent to the station so far (taps that moved a bus).
  int moves = 0;

  /// Bays of the level itself, before the VIP bay and locked bays.
  final int baseBays;

  /// Whether the VIP bay is open (roadmap 4.10).
  bool vip;

  /// Times the Recolor booster was used, to seed the next one.
  int recolorCount = 0;

  int _nextArrival = 0;

  /// The arrival number of the next bus sent to the station.
  int get nextArrival => _nextArrival;

  /// Whether anything was done since the level started: a bus sent, a
  /// booster used or a locked bay opened.
  bool get touched =>
      moves > 0 ||
      recolorCount > 0 ||
      station.bayCount > baseBays + (vip ? 1 : 0);

  BoardStatus get status => Outcome.of(columns, station, lot);

  /// Why the level is jammed, or null while it is not.
  JamCause? get jamCause => Outcome.cause(columns, station, lot);

  int get passengerCount =>
      columns.fold(0, (sum, column) => sum + column.length);

  /// The player tapped the bus [busId] in the lot (roadmap 4.2).
  TapResult tapBus(int busId) {
    final bus = lot.busById(busId);
    if (bus == null) {
      throw ArgumentError.value(busId, 'busId', 'not in the lot');
    }
    if (bus.lock != null) return TapLocked(bus);
    final barrier = lot.barrierOf(bus);
    if (barrier != null) return TapBarred(barrier);
    final blocker = lot.blockerOf(bus);
    if (blocker != null) return TapBlocked(blocker);
    return sendToStation(bus);
  }

  /// Moves [bus] from the lot to the leftmost empty bay and lets passengers
  /// board. The Crane booster calls this with [craned], ignoring blockers
  /// and locks: a lifted locked bus loses its lock, and its key is gone.
  TapResult sendToStation(Bus bus, {bool craned = false}) {
    final bay = station.firstEmptyBay;
    if (bay == null) return const TapStationFull();
    final hidden = lot.hiddenBuses;
    final lock = bus.lock;
    final open = bus.withLock(null);
    lot.remove(bus);
    station.park(bay, ParkedBus(bus: open, arrival: _nextArrival++));
    moves++;
    final revealed = [
      for (final other in hidden)
        if (!lot.isHidden(other)) other,
    ];
    return TapAccepted([
      BusParked(bus: open, bay: bay, craned: craned),
      if (revealed.isNotEmpty) BusesRevealed(revealed),
      if (lock != null) ..._dropKey(lock),
      ..._board(),
    ]);
  }

  /// Passengers get on (roadmap 4.3); a key carried on a bus opens its
  /// lock right after, a card its barrier (roadmap 4.12).
  List<BoardEvent> _board() => [
    for (final event in Boarding.run(columns, station)) ...[
      event,
      if (event is PassengerBoarded && event.key != null)
        ..._unlock(event.key!, event.bay),
      if (event is PassengerBoarded && event.card != null)
        ..._openBarrier(event.card!, event.bay),
    ],
  ];

  List<BoardEvent> _openBarrier(LockKind lock, int bay) {
    final hidden = lot.hiddenBuses;
    final barrier = lot.openBarrier(lock);
    if (barrier == null) return const [];
    final revealed = [
      for (final other in hidden)
        if (!lot.isHidden(other)) other,
    ];
    return [
      BarrierOpened(barrier: barrier, bay: bay),
      if (revealed.isNotEmpty) BusesRevealed(revealed),
    ];
  }

  List<BoardEvent> _unlock(LockKind lock, int bay) {
    final bus = lot.lockedWith(lock);
    if (bus == null) return const [];
    final open = bus.withLock(null);
    lot.replace(open);
    return [BusUnlocked(bus: open, lock: lock, bay: bay)];
  }

  List<BoardEvent> _dropKey(LockKind lock) {
    for (var column = 0; column < columns.length; column++) {
      final row = columns[column].dropKey(lock);
      if (row != null) {
        return [KeyDropped(lock: lock, column: column, row: row)];
      }
    }
    return const [];
  }

  /// Opens the VIP bay during the level (bought mid-level): one more bay
  /// and room for it. Does nothing when it is already open.
  List<BoardEvent> openVipBay() {
    if (vip || station.limit >= Station.maxBays) return const [];
    vip = true;
    station.raiseLimit();
    return addBay();
  }

  /// Adds a bay to the station (locked bay, revive, VIP).
  List<BoardEvent> addBay() {
    station.addBay();
    return [BayAdded(station.bayCount), ..._board()];
  }

  /// An independent copy, for the generator to try moves.
  Board copy() =>
      Board._(
          lot: lot.copy(),
          columns: [for (final column in columns) column.copy()],
          station: station.copy(),
          seed: seed,
          baseBays: baseBays,
          vip: vip,
        )
        ..moves = moves
        ..recolorCount = recolorCount
        .._nextArrival = _nextArrival;
}
