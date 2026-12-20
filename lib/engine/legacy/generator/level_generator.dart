import '../level/level_spec.dart';
import '../../math/rng.dart';
import '../../model/bus_color.dart';
import 'cluster_packer.dart';
import 'cluster_splitter.dart';
import 'difficulty_table.dart';
import 'level_params.dart';

/// Builds level N from `(N, seed)` (roadmap 8). Version 1.
///
/// The same level number and seed always give the same level, on every
/// machine. Changing what this class builds changes levels already played:
/// once levels are released, a new version must be added beside this one
/// instead (roadmap 8.5).
final class LevelGenerator {
  const LevelGenerator({this.table = const DifficultyTable()});

  /// Version of the generator, stored with the seeds.
  static const int version = 1;

  /// Seats in every bus (roadmap 4.1).
  static const int capacity = 20;

  /// Most buses of one color.
  static const int _maxPerColor = 6;

  final DifficultyTable table;

  LevelSpec build(int levelNumber, int seed) {
    final params = table.paramsFor(levelNumber);
    final rng = Rng(Rng.mul32(levelNumber, 0x9E3779B1) ^ seed);
    final buses = _busColors(params, rng);
    final passengers = {for (final color in BusColor.values) color: 0};
    for (final color in buses) {
      passengers[color] = passengers[color]! + capacity;
    }
    final clusters = const ClusterSplitter().split(passengers, rng);
    final columns = const ClusterPacker().pack(
      clusters,
      params.columnCount,
      rng,
    );
    rng.shuffle(buses);
    final lanes = [
      for (var lane = 0; lane < params.laneCount; lane++)
        [for (var i = lane; i < buses.length; i += params.laneCount) buses[i]],
    ];
    return LevelSpec(
      columns: columns,
      lanes: lanes,
      capacity: capacity,
      visibleRows: params.visibleRows,
      seed: seed,
    );
  }

  /// One bus of each color, the rest spread at random (at most
  /// [_maxPerColor] of a color).
  static List<BusColor> _busColors(LevelParams params, Rng rng) {
    final buses = List.of(BusColor.values);
    while (buses.length < params.busCount) {
      final color = BusColor.values[rng.nextInt(BusColor.values.length)];
      if (buses.where((c) => c == color).length < _maxPerColor) {
        buses.add(color);
      }
    }
    return buses;
  }
}
