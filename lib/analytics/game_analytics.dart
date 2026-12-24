import '../engine/commands/booster_kind.dart';
import '../engine/generator/level_generator.dart';
import 'analytics_sink.dart';

/// The game's analytics events (roadmap 10). Every level event carries the
/// level number and the generator version; win and jam also the play time
/// (real seconds of the level) and the taps.
class GameAnalytics {
  const GameAnalytics(this.sink);

  final AnalyticsSink sink;

  /// [vip]: the player owns the VIP bay (roadmap 4.10). Logged as 0 / 1.
  void levelStart(int levelNumber, {bool vip = false}) =>
      sink.log('level_start', {..._level(levelNumber), 'vip': vip ? 1 : 0});

  void levelWin(int levelNumber, {required int seconds, required int taps}) =>
      sink.log('level_win', _played(levelNumber, seconds, taps));

  void jam(int levelNumber, {required int seconds, required int taps}) =>
      sink.log('jam', _played(levelNumber, seconds, taps));

  void revive(int levelNumber, {required bool byAd}) => sink.log('revive', {
    ..._level(levelNumber),
    'paid_with': byAd ? 'ad' : 'coins',
  });

  /// A locked bay was opened by tapping it (roadmap 4.10).
  void bayOpen(int levelNumber, {required bool byAd}) => sink.log('bay_open', {
    ..._level(levelNumber),
    'paid_with': byAd ? 'ad' : 'coins',
  });

  void boosterUse(int levelNumber, BoosterKind kind) =>
      sink.log('booster_use', {..._level(levelNumber), 'booster': kind.name});

  /// The daily reward of [day] (1–7) was claimed, [doubled] by an ad.
  void dailyReward(int day, {required bool doubled}) =>
      sink.log('daily_reward', {'day': day, 'doubled': doubled ? 1 : 0});

  /// A daily challenge started: [day] of the month, [catchUp] when it is
  /// a missed day played later (roadmap 9).
  void dailyChallengeStart(int day, {required bool catchUp}) => sink.log(
    'daily_challenge_start',
    {'day': day, 'catch_up': catchUp ? 1 : 0},
  );

  void dailyChallengeWin(
    int day, {
    required bool catchUp,
    required int seconds,
    required int taps,
  }) => sink.log('daily_challenge_win', {
    'day': day,
    'catch_up': catchUp ? 1 : 0,
    'seconds': seconds,
    'taps': taps,
  });

  /// A coin shop [item] (`crane`, `craneCombo`, `weeklyPack`...) was
  /// bought for [price] coins.
  void coinShopBuy(String item, {required int price}) =>
      sink.log('coin_shop_buy', {'item': item, 'price': price});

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
