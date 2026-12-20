import '../math/rng.dart';
import '../model/bus_color.dart';

/// Builds the passenger columns from a boarding order (roadmap 8.3).
final class ColumnBuilder {
  const ColumnBuilder();

  /// Puts each passenger, in [boardings] order, at the far end of a random
  /// low column (no taller than the shortest + 1). In every column, the
  /// passenger nearer the curb boards earlier in the reference solution.
  List<List<BusColor>> build(
    List<BusColor> boardings,
    int columnCount,
    Rng rng,
  ) {
    final columns = [for (var i = 0; i < columnCount; i++) <BusColor>[]];
    for (final color in boardings) {
      final shortest = columns
          .map((column) => column.length)
          .reduce((a, b) => a < b ? a : b);
      final low = [
        for (var i = 0; i < columnCount; i++)
          if (columns[i].length <= shortest + 1) i,
      ];
      columns[low[rng.nextInt(low.length)]].add(color);
    }
    return columns;
  }
}
