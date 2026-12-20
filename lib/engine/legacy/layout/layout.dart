/// The roads of a level as the simulation sees them: one closed loop, an
/// entry road from the depot and an exit road off the screen. Every position
/// is a distance `s` along a road, in units (roadmap 3.4, 7).
///
/// The loop runs one way; `s` grows in the driving direction and wraps at
/// [perimeter].
final class Layout {
  const Layout({
    required this.perimeter,
    required this.entryS,
    required this.exitS,
    required this.entryLength,
    required this.exitLength,
    required this.curbPositions,
    required this.columnCount,
    required this.visibleRows,
  });

  /// Length of the loop.
  final int perimeter;

  /// Where buses from the depot join the loop.
  final int entryS;

  /// Where leaving buses turn off the loop onto the exit road.
  final int exitS;

  /// Length of the road from the depot to [entryS].
  final int entryLength;

  /// Length of the exit road, until a bus is fully off the screen.
  final int exitLength;

  /// Position along the loop of each column's curb tile center, column by
  /// column. Every curb lies on a pickup segment.
  final List<int> curbPositions;

  /// Columns of passengers in the zone.
  final int columnCount;

  /// Rows of passengers drawn near the curb; deeper rows fade out.
  final int visibleRows;

  /// Distance from [from] forwards to [to] along the loop, in `[0, perimeter)`.
  int distanceAhead(int from, int to) => (to - from) % perimeter;
}
