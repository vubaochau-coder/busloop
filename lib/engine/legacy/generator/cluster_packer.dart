import '../../math/rng.dart';
import '../../model/bus_color.dart';
import 'cluster.dart';

/// Stacks clusters into columns from the curb outwards (roadmap 8.2).
///
/// Columns are paired into slots 2 columns wide. Each cluster goes on the
/// lowest slot: 4 columns wide (`size / 4` rows) when the next slot is as
/// high, which is preferred, otherwise 2 columns wide (`size / 2` rows).
/// Among the next few clusters, one whose color differs from what it would
/// sit on is chosen, so a color is spread over many columns and depths.
final class ClusterPacker {
  const ClusterPacker();

  /// Clusters looked at when choosing the next one.
  static const int _lookAhead = 6;

  /// Passenger colors of each of [columnCount] (even) columns, curb first.
  List<List<BusColor>> pack(List<Cluster> clusters, int columnCount, Rng rng) {
    final columns = [for (var c = 0; c < columnCount; c++) <BusColor>[]];
    final slots = columnCount ~/ 2;
    final pending = List.of(clusters);
    while (pending.isNotEmpty) {
      final slot = _lowestSlot(columns, slots);
      final wide = _canGoWide(columns, slot, slots) && rng.nextInt(4) > 0;
      final index = _choose(pending, columns, slot, wide: wide);
      final cluster = pending.removeAt(index);
      final width = wide ? 4 : 2;
      final rows = cluster.size ~/ width;
      for (var c = slot * 2; c < slot * 2 + width; c++) {
        columns[c].addAll(List.filled(rows, cluster.color));
      }
    }
    return columns;
  }

  static int _lowestSlot(List<List<BusColor>> columns, int slots) {
    var best = 0;
    for (var slot = 1; slot < slots; slot++) {
      if (columns[slot * 2].length < columns[best * 2].length) best = slot;
    }
    return best;
  }

  static bool _canGoWide(List<List<BusColor>> columns, int slot, int slots) =>
      slot + 1 < slots &&
      columns[slot * 2 + 2].length == columns[slot * 2].length;

  /// Index in [pending] of the cluster to place on [slot]: the first of the
  /// next few whose color differs from the color below it, preferring small
  /// clusters when only 2 columns are free (tall thin clusters look bad).
  static int _choose(
    List<Cluster> pending,
    List<List<BusColor>> columns,
    int slot, {
    required bool wide,
  }) {
    final below = {
      for (var c = slot * 2; c < slot * 2 + (wide ? 4 : 2); c++)
        if (columns[c].isNotEmpty) columns[c].last,
    };
    final limit = pending.length < _lookAhead ? pending.length : _lookAhead;
    for (final maxSize in [wide ? 16 : 8, 16]) {
      for (var i = 0; i < limit; i++) {
        final cluster = pending[i];
        if (cluster.size <= maxSize && !below.contains(cluster.color)) {
          return i;
        }
      }
    }
    return 0;
  }
}
