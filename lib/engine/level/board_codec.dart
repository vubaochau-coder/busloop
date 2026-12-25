import '../model/bus_color.dart';
import '../model/column.dart';
import '../model/lock_kind.dart';
import '../model/lot.dart';
import '../model/parked_bus.dart';
import '../model/passenger.dart';
import '../model/passenger_kind.dart';
import '../model/station.dart';
import '../rules/board.dart';
import 'barrier_codec.dart';
import 'bus_codec.dart';

/// A board in the middle of a level as JSON, to go on with it later
/// (roadmap 3.3). It holds the whole state, not the moves made: a rule or
/// a generator changed by an app update leaves a saved board as it was.
abstract final class BoardCodec {
  static Map<String, Object?> toJson(Board board) => {
    'width': board.lot.width,
    'height': board.lot.height,
    // In the order of the lot: the Recolor booster goes by it.
    'buses': [
      for (final bus in board.lot.buses)
        {'id': bus.id, ...BusCodec.toJson(bus)},
    ],
    'barriers': [
      for (final barrier in board.lot.barriers) BarrierCodec.toJson(barrier),
    ],
    'columns': [
      for (final column in board.columns)
        [for (final passenger in column.passengers) _passenger(passenger)],
    ],
    'bays': [
      for (final parked in board.station.bays)
        parked == null ? null : _parked(parked),
    ],
    'limit': board.station.limit,
    'seed': board.seed,
    'baseBays': board.baseBays,
    'vip': board.vip,
    'moves': board.moves,
    'recolorCount': board.recolorCount,
    'nextArrival': board.nextArrival,
  };

  /// Throws when [json] is not a board.
  static Board fromJson(Map<String, dynamic> json) => Board.restored(
    lot: Lot(
      width: json['width'] as int,
      height: json['height'] as int,
      buses: [
        for (final bus in _maps(json['buses']))
          BusCodec.fromJson(bus['id'] as int, bus),
      ],
      barriers: _maps(json['barriers']).map(BarrierCodec.fromJson),
    ),
    columns: [
      for (final column in json['columns'] as List)
        Column(_maps(column).map(_passengerFrom)),
    ],
    station: Station.restored([
      for (final parked in json['bays'] as List)
        parked == null ? null : _parkedFrom(parked as Map<String, dynamic>),
    ], limit: json['limit'] as int),
    seed: json['seed'] as int,
    baseBays: json['baseBays'] as int,
    vip: json['vip'] as bool,
    moves: json['moves'] as int,
    recolorCount: json['recolorCount'] as int,
    nextArrival: json['nextArrival'] as int,
  );

  static Iterable<Map<String, dynamic>> _maps(Object? json) =>
      (json as List).cast<Map<String, dynamic>>();

  static Map<String, Object?> _passenger(Passenger passenger) => {
    'color': passenger.color.name,
    if (passenger.kind != PassengerKind.normal) 'kind': passenger.kind.name,
    if (passenger.key != null) 'key': passenger.key!.name,
    if (passenger.card != null) 'card': passenger.card!.name,
  };

  static Passenger _passengerFrom(Map<String, dynamic> json) => Passenger(
    BusColor.values.byName(json['color'] as String),
    kind: switch (json['kind']) {
      final String name => PassengerKind.values.byName(name),
      _ => PassengerKind.normal,
    },
    key: _lock(json['key']),
    card: _lock(json['card']),
  );

  static LockKind? _lock(Object? name) =>
      name == null ? null : LockKind.values.byName(name as String);

  static Map<String, Object?> _parked(ParkedBus parked) => {
    'id': parked.bus.id,
    'bus': BusCodec.toJson(parked.bus),
    'arrival': parked.arrival,
    'passengerCount': parked.passengerCount,
  };

  static ParkedBus _parkedFrom(Map<String, dynamic> json) => ParkedBus(
    bus: BusCodec.fromJson(
      json['id'] as int,
      json['bus'] as Map<String, dynamic>,
    ),
    arrival: json['arrival'] as int,
    passengerCount: json['passengerCount'] as int,
  );
}
