import '../engine/commands/booster_kind.dart';
import '../engine/generator/level_generator.dart';
import 'analytics_sink.dart';

/// The game's analytics events (roadmap 10). Every level event carries the
/// level number and the generator version; win and jam also the play time
/// (real seconds of the level) and the taps.
class GameAnalytics {
  const GameAnalytics(this.sink);

  final AnalyticsSink sink;

  void levelStart(int levelNumber) =>
      sink.log('level_start', _level(levelNumber));

  void levelWin(int levelNumber, {required int seconds, required int taps}) =>
      sink.log('level_win', _played(levelNumber, seconds, taps));

  void jam(int levelNumber, {required int seconds, required int taps}) =>
      sink.log('jam', _played(levelNumber, seconds, taps));

  void revive(int levelNumber, {required bool byAd}) => sink.log('revive', {
    ..._level(levelNumber),
    'paid_with': byAd ? 'ad' : 'coins',
  });

  void boosterUse(int levelNumber, BoosterKind kind) =>
      sink.log('booster_use', {..._level(levelNumber), 'booster': kind.name});

  Map<String, Object> _level(int levelNumber) => {
    'level_number': levelNumber,
    'generator_version': LevelGenerator.version,
  };

  Map<String, Object> _played(int levelNumber, int seconds, int taps) => {
    ..._level(levelNumber),
    'seconds': seconds,
    'taps': taps,
  };
}
