part of 'board_event.dart';

/// Hidden buses whose way out just cleared: they show their color now
/// (roadmap 4.11).
final class BusesRevealed extends BoardEvent {
  const BusesRevealed(this.buses);

  final List<Bus> buses;

  @override
  String toString() =>
      'BusesRevealed(${buses.map((bus) => bus.id).join(', ')})';
}
