import '../math/fixed_point.dart';
import 'layout.dart';

/// Builds the MVP layout (roadmap 7): a loop running counterclockwise around
/// one zone of columns, with the pickup segment on the bottom edge.
///
/// The road is 2 tiles wide and buses drive on its centerline, 1 tile away
/// from the zone. Corners are quarter circles of radius 1 tile on the
/// centerline (outer radius 2 tiles). `s = 0` is the left end of the bottom
/// edge, which is also the entry, so a bus picks up passengers right after
/// joining; the exit is the right end of the bottom edge.
final class RectLayoutBuilder {
  const RectLayoutBuilder({
    required this.columnCount,
    required this.visibleRows,
    this.entryTiles = 4,
    this.exitTiles = 7,
  });

  final int columnCount;
  final int visibleRows;

  /// Length of the entry road from the depot, in tiles: one bus waiting to
  /// merge plus the corner, just enough to show where buses come from.
  final int entryTiles;

  /// Length of the exit road until a bus is off the screen, in tiles.
  final int exitTiles;

  Layout build() {
    final width = tilesToUnits(columnCount);
    final height = tilesToUnits(visibleRows);
    final corner = quarterArcLength(unitsPerTile);
    return Layout(
      perimeter: 2 * (width + height) + 4 * corner,
      entryS: 0,
      exitS: width,
      entryLength: tilesToUnits(entryTiles),
      exitLength: tilesToUnits(exitTiles),
      curbPositions: [
        for (var c = 0; c < columnCount; c++)
          tilesToUnits(c) + unitsPerTile ~/ 2,
      ],
      columnCount: columnCount,
      visibleRows: visibleRows,
    );
  }
}
