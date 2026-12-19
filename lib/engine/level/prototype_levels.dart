import '../math/rng.dart';
import '../model/bus_color.dart';
import 'level_spec.dart';

/// Quick random levels for the Flame prototype (roadmap stage 3), until the
/// real generator and solver of stage 4 replace them. Not checked for a way
/// to win.
///
/// The zone is cut into bands two rows high, each band into 2×2 blocks; every
/// block is one cluster of 4 passengers of one color. Buses (20 seats) are
/// shuffled and dealt to the lanes in turn.
final class PrototypeLevels {
  const PrototypeLevels();

  static const int capacity = 20;

  /// A level with [passengersPerColor] (a multiple of 20) of each of the six
  /// colors in [columnCount] (even) columns.
  LevelSpec build({
    required int passengersPerColor,
    required int laneCount,
    required int seed,
    int columnCount = 10,
    int visibleRows = 10,
  }) {
    final rng = Rng(seed);
    final clusters = [
      for (final color in BusColor.values)
        for (var i = 0; i < passengersPerColor ~/ 4; i++) color,
    ];
    rng.shuffle(clusters);
    final blocksPerBand = columnCount ~/ 2;
    final columns = [for (var c = 0; c < columnCount; c++) <BusColor>[]];
    for (var i = 0; i < clusters.length; i++) {
      final left = (i % blocksPerBand) * 2;
      for (final column in [columns[left], columns[left + 1]]) {
        column.addAll([clusters[i], clusters[i]]);
      }
    }
    final buses = [
      for (final color in BusColor.values)
        for (var i = 0; i < passengersPerColor ~/ capacity; i++) color,
    ];
    rng.shuffle(buses);
    return LevelSpec(
      columns: columns,
      lanes: [
        for (var lane = 0; lane < laneCount; lane++)
          [for (var i = lane; i < buses.length; i += laneCount) buses[i]],
      ],
      capacity: capacity,
      visibleRows: visibleRows,
    );
  }
}
