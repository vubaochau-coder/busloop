/// What the difficulty table asks of one level (roadmap 9).
final class LevelParams {
  const LevelParams({
    required this.busCount,
    required this.laneCount,
    this.columnCount = 10,
    this.visibleRows = 12,
  });

  /// Buses in the level, at least one per color; passengers are
  /// `busCount × capacity`.
  final int busCount;

  /// Depot lanes: the main difficulty knob (fewer is harder).
  final int laneCount;

  /// Columns of passengers (even: clusters are 2 or 4 columns wide).
  final int columnCount;

  /// Rows of passengers drawn near the curb.
  final int visibleRows;
}
