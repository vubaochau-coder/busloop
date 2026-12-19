/// Fixed-point units of the engine (roadmap 3.4): positions and speeds are
/// integers, never doubles, so every device computes the same game.
library;

/// Sub-units in one tile.
const int unitsPerTile = 4096;

/// Simulation ticks in one second of game time at 1x speed.
const int ticksPerSecond = 60;

/// [tiles] whole tiles in units.
int tilesToUnits(int tiles) => tiles * unitsPerTile;

/// A speed given in thousandths of a tile per second, in units per tick.
int unitsPerTick(int milliTilesPerSecond) =>
    milliTilesPerSecond * unitsPerTile ~/ (1000 * ticksPerSecond);

/// An acceleration given in thousandths of a tile per second squared, in
/// units per tick squared.
int unitsPerTickSquared(int milliTilesPerSecondSquared) =>
    milliTilesPerSecondSquared *
    unitsPerTile ~/
    (1000 * ticksPerSecond * ticksPerSecond);

/// Length of a quarter circle of [radius] units (π/2 ≈ 3217/2048).
int quarterArcLength(int radius) => radius * 3217 ~/ 2048;
