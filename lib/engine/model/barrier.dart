import 'heading.dart';
import 'lock_kind.dart';

/// A barrier on the edge between two lot tiles, or between a tile and the
/// lot edge (roadmap 4.12): it takes no tile, and stops every bus driving
/// across that edge until the passenger holding its card of [lock] gets on
/// a bus. It stands on the [side] of tile ([x], [y]).
final class Barrier {
  const Barrier({
    required this.x,
    required this.y,
    required this.side,
    required this.lock,
  });

  final int x;
  final int y;
  final Heading side;
  final LockKind lock;

  /// Whether a bus stepping from tile ([fromX], [fromY]) towards [heading]
  /// drives across this barrier.
  bool stops(int fromX, int fromY, Heading heading) =>
      (fromX == x && fromY == y && heading == side) ||
      (fromX + heading.dx == x &&
          fromY + heading.dy == y &&
          heading == side.opposite);

  /// Whether this barrier stands on the same edge as [other].
  bool sameEdge(Barrier other) => other.stops(x, y, side);

  @override
  String toString() => 'Barrier(${lock.name} at $x,$y ${side.name})';
}
