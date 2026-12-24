import '../math/rng.dart';
import '../model/lock_kind.dart';
import 'generator_params.dart';

/// The difficulty of every level number (roadmap 9). Packaged with the app,
/// never set remotely: changing a row changes released levels (roadmap 8.5).
abstract final class DifficultyTable {
  static GeneratorParams paramsFor(int levelNumber) {
    if (levelNumber < 1) {
      throw RangeError.value(levelNumber, 'levelNumber', 'starts at 1');
    }
    if (levelNumber == 1) return _first;
    if (levelNumber <= 5) return _early(levelNumber);
    if (levelNumber <= 10) return _middle(levelNumber);
    if (levelNumber <= 20) return _late(levelNumber);
    return _endless(levelNumber);
  }

  static const GeneratorParams _first = GeneratorParams(
    width: 6,
    height: 6,
    busCount: 7,
    colorCount: 2,
    bayCount: 4,
    conc: 2,
    longPercent: 15,
    minBlockedPercent: 30,
    columnCount: 6,
    minWinPercent: 100,
    maxWinPercent: 100,
  );

  /// Levels 2–5: 10 to 14 buses.
  static GeneratorParams _early(int n) => GeneratorParams(
    width: 7,
    height: 8,
    busCount: 10 + ((n - 2) * 4) ~/ 3,
    colorCount: 3,
    bayCount: 4,
    conc: 2,
    longPercent: 20,
    minBlockedPercent: 40,
    columnCount: 8,
    minWinPercent: 80,
    maxWinPercent: 100,
  );

  /// Levels 6–10: 16 to 22 buses.
  static GeneratorParams _middle(int n) => GeneratorParams(
    width: 9,
    height: 9,
    busCount: 16 + ((n - 6) * 6) ~/ 4,
    colorCount: 4,
    bayCount: 4,
    conc: 3,
    longPercent: 25,
    minBlockedPercent: 50,
    columnCount: 10,
    minWinPercent: 50,
    maxWinPercent: 85,
  );

  /// Levels 11–20: 24 to 30 buses.
  static GeneratorParams _late(int n) => GeneratorParams(
    width: 10,
    height: 10,
    busCount: 24 + ((n - 11) * 6) ~/ 9,
    colorCount: 5,
    bayCount: 4,
    conc: 3,
    longPercent: 25,
    minBlockedPercent: 55,
    columnCount: 10,
    minWinPercent: 30,
    maxWinPercent: 65,
  );

  /// Levels 21 and on: 30 to 36 buses and 25–30% long buses, in cycles so
  /// that consecutive levels differ.
  static GeneratorParams _endless(int n) => GeneratorParams(
    width: 11,
    height: 11,
    busCount: 30 + (n - 21) % 7,
    colorCount: 6,
    bayCount: 4,
    conc: 3,
    longPercent: 25 + (n - 21) % 6,
    minBlockedPercent: 60,
    columnCount: 12,
    minWinPercent: 15,
    maxWinPercent: 45,
    hiddenCount: hiddenCountFor(n),
  );

  /// Level that brings hidden buses (roadmap 4.9, 4.11).
  static const int hiddenFrom = 30;

  /// Hidden buses of level [n]: 3 on the level that brings them, then 4
  /// to 6 in cycles.
  /// Level that brings locked buses (roadmap 4.12).
  static const int lockFrom = 35;

  /// Percent of levels from [lockFrom] on with locked buses.
  static const int lockPercent = 60;

  /// Locked buses of level [n], drawn from [rng]: 1 on the level that
  /// brings them, then 1 or 2 on [lockPercent]% of the levels, at random.
  static int lockCountFor(int n, Rng rng) {
    if (n < lockFrom) return 0;
    if (n == lockFrom) return 1;
    if (rng.nextInt(100) >= lockPercent) return 0;
    return 1 + rng.nextInt(LockKind.values.length);
  }

  /// Level that brings barriers (roadmap 4.12).
  static const int barrierFrom = 40;

  /// Barriers of level [n], drawn from [rng]: 1 on the level that brings
  /// them, then 1 or 2 on every level, at random.
  static int barrierCountFor(int n, Rng rng) {
    if (n < barrierFrom) return 0;
    if (n == barrierFrom) return 1;
    return 1 + rng.nextInt(LockKind.values.length);
  }

  static int hiddenCountFor(int n) {
    if (n < hiddenFrom) return 0;
    if (n == hiddenFrom) return 3;
    return 4 + (n - hiddenFrom - 1) % 3;
  }
}
