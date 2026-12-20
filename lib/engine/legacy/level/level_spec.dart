import '../../model/bus_color.dart';

/// A level ready to play: the passengers of each column and the buses of
/// each depot lane. Built by the generator (roadmap 8) or by hand.
final class LevelSpec {
  const LevelSpec({
    required this.columns,
    required this.lanes,
    this.capacity = 20,
    this.maxLoopBuses = 5,
    this.visibleRows = 12,
    this.seed = 0,
  });

  /// Passenger colors of each column, from the curb outwards.
  final List<List<BusColor>> columns;

  /// Bus colors of each depot lane, front first.
  final List<List<BusColor>> lanes;

  /// Seats in every bus.
  final int capacity;

  /// Buses that may take a place on the loop at once.
  final int maxLoopBuses;

  /// Rows of passengers drawn near the curb.
  final int visibleRows;

  /// Seed the level was generated from (0 for levels drawn by hand). Also
  /// seeds the Shuffle Lanes booster, so it stays deterministic.
  final int seed;

  /// Reasons this level breaks the rules of roadmap 8.1, empty when valid:
  /// for every color, passengers must fill exactly that color's buses.
  List<String> problems() {
    final result = <String>[
      if (columns.isEmpty) 'no columns',
      if (lanes.isEmpty || lanes.length > 4) '${lanes.length} lanes, need 1-4',
      if (capacity <= 0) 'capacity $capacity',
      if (maxLoopBuses <= 0) 'maxLoopBuses $maxLoopBuses',
    ];
    for (final color in BusColor.values) {
      final passengers = _count(columns, color);
      final seats = _count(lanes, color) * capacity;
      if (passengers != seats) {
        result.add('${color.name}: $passengers passengers, $seats seats');
      }
    }
    return result;
  }

  static int _count(List<List<BusColor>> groups, BusColor color) => groups.fold(
    0,
    (sum, group) => sum + group.where((c) => c == color).length,
  );
}
