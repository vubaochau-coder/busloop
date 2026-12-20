part of 'board_event.dart';

/// The Recolor booster repainted the buses in the lot.
final class BusesRecolored extends BoardEvent {
  const BusesRecolored(this.buses);

  /// Every bus in the lot, with its new color.
  final List<Bus> buses;

  @override
  String toString() => 'BusesRecolored(${buses.length})';
}
