import 'lock_kind.dart';

/// Where the key of [lock] waits in a level: the passenger at [row] of
/// [column], rows counted from the curb (roadmap 4.12).
final class KeySpot {
  const KeySpot({required this.column, required this.row, required this.lock});

  final int column;
  final int row;
  final LockKind lock;

  @override
  String toString() => 'KeySpot(${lock.name} at $column,$row)';
}
