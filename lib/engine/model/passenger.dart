import 'bus_color.dart';
import 'passenger_kind.dart';

/// One passenger waiting in a column.
final class Passenger {
  const Passenger(this.color, {this.kind = PassengerKind.normal});

  final BusColor color;
  final PassengerKind kind;
}
