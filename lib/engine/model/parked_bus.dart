import 'bus.dart';

/// A bus waiting in a bay of the station, with the passengers it has taken
/// so far.
final class ParkedBus {
  ParkedBus({
    required this.bus,
    required this.arrival,
    this.passengerCount = 0,
  });

  final Bus bus;

  /// Order of arrival at the station: earlier buses board first (roadmap 4.3).
  final int arrival;

  int passengerCount;

  bool get isFull => passengerCount >= bus.capacity;

  ParkedBus copy() =>
      ParkedBus(bus: bus, arrival: arrival, passengerCount: passengerCount);
}
