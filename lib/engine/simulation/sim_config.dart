import '../math/fixed_point.dart';

/// Tuning of the simulation, in fixed-point units (roadmap 4). Values are
/// first targets, to be tuned with the prototype (roadmap 13).
final class SimConfig {
  const SimConfig({
    this.busLength = 3 * unitsPerTile,
    this.busSpeed = 4000 * unitsPerTile ~/ (1000 * ticksPerSecond),
    this.leavingSpeed = 5000 * unitsPerTile ~/ (1000 * ticksPerSecond),
    this.minGap = 3 * unitsPerTile * 135 ~/ 100,
    this.boardIntervalTicks = 5,
    this.gravity =
        40000 * unitsPerTile ~/ (1000 * ticksPerSecond * ticksPerSecond),
    this.jamTicks = 90,
  });

  /// Length of a bus (3 tiles).
  final int busLength;

  /// Speed of a bus, units per tick (4 tiles per second).
  final int busSpeed;

  /// Speed of a full or leaving bus, units per tick (1.25 × [busSpeed]).
  final int leavingSpeed;

  /// Smallest distance between the fronts of two buses (1.35 × bus length).
  final int minGap;

  /// Ticks between two passengers boarding the same bus (≈ 83 ms).
  final int boardIntervalTicks;

  /// Falling acceleration of columns, units per tick squared (40 tiles/s²).
  final int gravity;

  /// Ticks the loop must stay stuck before the level counts as jammed
  /// (1.5 s).
  final int jamTicks;
}
