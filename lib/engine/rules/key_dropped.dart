part of 'board_event.dart';

/// The Crane lifted the bus locked with [lock]: its key, held by the
/// passenger at [row] of [column], is gone (roadmap 4.12).
final class KeyDropped extends BoardEvent {
  const KeyDropped({
    required this.lock,
    required this.column,
    required this.row,
  });

  final LockKind lock;
  final int column;
  final int row;

  @override
  String toString() => 'KeyDropped(${lock.name} at $column,$row)';
}
