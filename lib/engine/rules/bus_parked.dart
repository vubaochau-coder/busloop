part of 'board_event.dart';

/// A bus left the lot and took [bay]; [craned] when the Crane booster
/// lifted it over the buses in its way.
final class BusParked extends BoardEvent {
  const BusParked({required this.bus, required this.bay, this.craned = false});

  final Bus bus;
  final int bay;
  final bool craned;

  @override
  String toString() =>
      'BusParked(${bus.id} -> $bay${craned ? ', craned' : ''})';
}
