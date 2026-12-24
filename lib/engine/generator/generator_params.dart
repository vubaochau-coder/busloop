/// The difficulty knobs of one level (roadmap 8, 9). Percentages are whole
/// numbers so the generator stays integer-only (roadmap 3.4).
final class GeneratorParams {
  const GeneratorParams({
    required this.width,
    required this.height,
    required this.busCount,
    required this.colorCount,
    required this.bayCount,
    required this.conc,
    required this.longPercent,
    required this.minBlockedPercent,
    required this.columnCount,
    required this.minWinPercent,
    required this.maxWinPercent,
    this.hiddenCount = 0,
  });

  /// Lot size in tiles.
  final int width;
  final int height;

  final int busCount;
  final int colorCount;

  /// Bays at the start of the level.
  final int bayCount;

  /// Buses the reference solution keeps at the station at once (roadmap 8.3).
  final int conc;

  /// Chance that a bus is 3 tiles long, in percent.
  final int longPercent;

  /// Least share of buses blocked at the start, in percent.
  final int minBlockedPercent;

  /// Passenger columns in the zone.
  final int columnCount;

  /// Range of the random-play win rate, in percent (roadmap 8.4).
  final int minWinPercent;
  final int maxWinPercent;

  /// Hidden buses (roadmap 4.11), picked among the buses blocked at the
  /// start; fewer when not enough buses are blocked.
  final int hiddenCount;
}
