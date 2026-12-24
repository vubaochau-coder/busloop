part of 'board_event.dart';

/// The passenger holding the key of [lock] got on the bus in [bay]: [bus]
/// in the lot is no longer locked (roadmap 4.12).
final class BusUnlocked extends BoardEvent {
  const BusUnlocked({required this.bus, required this.lock, required this.bay});

  /// The bus as it stands in the lot, now without its lock.
  final Bus bus;
  final LockKind lock;
  final int bay;

  @override
  String toString() => 'BusUnlocked(${bus.id}, ${lock.name})';
}
