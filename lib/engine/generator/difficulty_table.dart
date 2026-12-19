import 'level_params.dart';

/// The difficulty of each level number, rising simply (roadmap 9). Packaged
/// with the app, never changed remotely: a released level must stay the
/// same.
final class DifficultyTable {
  const DifficultyTable();

  /// Most buses in a level (480 passengers).
  static const int maxBuses = 24;

  LevelParams paramsFor(int levelNumber) {
    if (levelNumber <= 1) return const LevelParams(busCount: 6, laneCount: 3);
    if (levelNumber <= 10) {
      return LevelParams(
        busCount: 9 + (levelNumber - 2) * 3 ~/ 8,
        laneCount: 4,
      );
    }
    if (levelNumber <= 30) {
      return LevelParams(
        busCount: 12 + (levelNumber - 11) * 6 ~/ 19,
        laneCount: levelNumber <= 20 ? 4 : 3,
      );
    }
    final buses = 18 + (levelNumber - 31) ~/ 12;
    return LevelParams(
      busCount: buses > maxBuses ? maxBuses : buses,
      laneCount: 3,
    );
  }
}
