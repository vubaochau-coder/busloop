import 'bus_color.dart';
import 'lock_kind.dart';
import 'passenger_kind.dart';

/// One passenger waiting in a column.
final class Passenger {
  const Passenger(this.color, {this.kind = PassengerKind.normal, this.key});

  final BusColor color;
  final PassengerKind kind;

  /// The key this passenger holds (roadmap 4.12): getting on a bus opens
  /// the bus locked with it.
  final LockKind? key;

  /// The same passenger without a key (its lock was lifted by the Crane).
  Passenger withoutKey() => Passenger(color, kind: kind);
}
