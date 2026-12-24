import 'lock_kind.dart';

/// Where the card that opens the barrier of [lock] waits in a level: the
/// passenger at [row] of [column], rows counted from the curb (roadmap
/// 4.12).
final class CardSpot {
  const CardSpot({required this.column, required this.row, required this.lock});

  final int column;
  final int row;
  final LockKind lock;

  @override
  String toString() => 'CardSpot(${lock.name} at $column,$row)';
}
