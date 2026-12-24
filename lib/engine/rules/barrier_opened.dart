part of 'board_event.dart';

/// The passenger holding the card of [barrier] got on the bus in [bay]:
/// the barrier is open (roadmap 4.12).
final class BarrierOpened extends BoardEvent {
  const BarrierOpened({required this.barrier, required this.bay});

  final Barrier barrier;
  final int bay;

  @override
  String toString() => 'BarrierOpened(${barrier.lock.name})';
}
