import 'passenger.dart';

/// A column of passengers in the zone, listed from the curb outwards:
/// only `passengers.first` can board. When they leave, the rest of the
/// column falls one tile towards the curb (roadmap 4.1).
final class Column {
  Column(Iterable<Passenger> passengers) : _passengers = List.of(passengers);

  final List<Passenger> _passengers;

  List<Passenger> get passengers => List.unmodifiable(_passengers);

  bool get isEmpty => _passengers.isEmpty;

  int get length => _passengers.length;

  /// The passenger standing on the curb, if any.
  Passenger? get curbPassenger => isEmpty ? null : _passengers.first;

  Passenger takeCurbPassenger() => _passengers.removeAt(0);

  Column copy() => Column(_passengers);
}
