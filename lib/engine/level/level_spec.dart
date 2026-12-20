import '../model/bus.dart';
import '../model/bus_color.dart';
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
  ];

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
