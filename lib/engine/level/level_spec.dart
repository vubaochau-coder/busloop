import '../model/barrier.dart';
import '../model/bus.dart';
import '../model/bus_color.dart';
import '../model/card_spot.dart';
import '../model/heading.dart';
import '../model/key_spot.dart';
import '../model/lock_kind.dart';
import '../model/station.dart';

/// Everything needed to rebuild a level (roadmap 4.1, 8.5).
final class LevelSpec {
  const LevelSpec({
    required this.width,
    required this.height,
    required this.buses,
    required this.columns,
    required this.bayCount,
    this.seed = 0,
    this.keys = const [],
    this.barriers = const [],
    this.cards = const [],
  });

  /// Lot size in tiles.
  final int width;
  final int height;

  final List<Bus> buses;

  /// Passenger colors per column, from the curb outwards.
  final List<List<BusColor>> columns;

  /// Bays at the start of the level.
  final int bayCount;

  /// Seed of the level, also used by the Recolor booster.
  final int seed;

  /// Passengers holding the key of a locked bus (roadmap 4.12).
  final List<KeySpot> keys;

  /// Barriers on lot edges, and the passengers holding the cards that open
  /// them (roadmap 4.12).
  final List<Barrier> barriers;
  final List<CardSpot> cards;

  int get passengerCount =>
      columns.fold(0, (sum, column) => sum + column.length);

  /// Rule violations (roadmap 4.1); empty when the level is valid.
  List<String> problems() => [
    if (width < 1 || height < 1) 'lot must be at least 1 × 1',
    if (bayCount < 1 || bayCount > Station.maxBays)
      'bayCount must be 1..${Station.maxBays}',
    if (columns.isEmpty) 'zone needs at least one column',
    ..._busProblems(),
    ..._countProblems(),
    ..._lockProblems(),
    ..._barrierProblems(),
  ];

  /// Each barrier stands on a free lot edge and its card is with one
  /// passenger who holds nothing else.
  Iterable<String> _barrierProblems() sync* {
    for (final lock in LockKind.values) {
      final barred = barriers.where((barrier) => barrier.lock == lock).length;
      final held = cards.where((spot) => spot.lock == lock).length;
      if (barred > 1 || held != barred) {
        yield '${lock.name}: $barred barriers, $held cards';
      }
    }
    for (final barrier in barriers) {
      if (barrier.x < 0 ||
          barrier.y < 0 ||
          barrier.x >= width ||
          barrier.y >= height) {
        yield '$barrier is outside the lot';
      }
      for (final bus in buses) {
        final tiles = bus.tiles;
        for (var i = 0; i + 1 < tiles.length; i++) {
          if (_crossesInside(barrier, tiles[i], tiles[i + 1])) {
            yield '$barrier cuts through $bus';
          }
        }
      }
    }
    final held = {for (final spot in keys) (spot.column, spot.row)};
    for (final spot in cards) {
      final inZone =
          spot.column >= 0 &&
          spot.column < columns.length &&
          spot.row >= 0 &&
          spot.row < columns[spot.column].length;
      if (!inZone) yield '$spot is outside the zone';
      if (!held.add((spot.column, spot.row))) yield '$spot holds two things';
    }
  }

  /// Whether [barrier] stands on the edge between tiles [a] and [b].
  static bool _crossesInside(Barrier barrier, (int, int) a, (int, int) b) =>
      barrier.sameEdge(
        Barrier(x: a.$1, y: a.$2, side: _towards(a, b), lock: barrier.lock),
      );

  static Heading _towards((int, int) a, (int, int) b) => b.$1 > a.$1
      ? Heading.right
      : b.$1 < a.$1
      ? Heading.left
      : b.$2 > a.$2
      ? Heading.down
      : Heading.up;

  /// Each lock is on one bus and its key with one passenger.
  Iterable<String> _lockProblems() sync* {
    for (final lock in LockKind.values) {
      final locked = buses.where((bus) => bus.lock == lock).length;
      final held = keys.where((spot) => spot.lock == lock).length;
      if (locked > 1 || held != locked) {
        yield '${lock.name}: $locked locked buses, $held keys';
      }
    }
    final spots = <(int, int)>{};
    for (final spot in keys) {
      final inZone =
          spot.column >= 0 &&
          spot.column < columns.length &&
          spot.row >= 0 &&
          spot.row < columns[spot.column].length;
      if (!inZone) yield '$spot is outside the zone';
      if (!spots.add((spot.column, spot.row))) yield '$spot holds two keys';
    }
  }

  Iterable<String> _busProblems() sync* {
    final taken = <(int, int)>{};
    final ids = <int>{};
    for (final bus in buses) {
      if (!ids.add(bus.id)) yield 'duplicate bus id ${bus.id}';
      if (bus.length < 2 || bus.length > 3) yield '$bus must be 2 or 3 long';
      for (final (x, y) in bus.tiles) {
        if (x < 0 || y < 0 || x >= width || y >= height) {
          yield '$bus is outside the lot';
        } else if (!taken.add((x, y))) {
          yield '$bus overlaps another bus at $x,$y';
        }
      }
    }
  }

  /// Passengers of each color must fill the buses of that color exactly.
  Iterable<String> _countProblems() sync* {
    for (final color in BusColor.values) {
      final seats = buses
          .where((bus) => bus.color == color)
          .fold(0, (sum, bus) => sum + bus.capacity);
      final passengers = columns
          .expand((column) => column)
          .where((c) => c == color)
          .length;
      if (seats != passengers) {
        yield '${color.name}: $passengers passengers for $seats seats';
      }
    }
  }
}
