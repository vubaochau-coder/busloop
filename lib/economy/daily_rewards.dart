import '../data/daily_reward.dart';
import '../data/game_store.dart';
import 'daily_prize.dart';
import 'economy_config.dart';

/// The daily reward (roadmap 10): one prize per calendar day of the phone,
/// going round [EconomyConfig.dailyPrizes]. A missed day does not reset the
/// round: the next claim simply gives the next day. Offered once level 1 is
/// won, so a first launch goes straight to play.
final class DailyRewards {
  DailyRewards({
    required this.store,
    required this.economy,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final GameStore store;
  final EconomyConfig economy;
  final DateTime Function() _clock;

  /// Levels won before the first offer.
  static const firstAfterWins = 1;

  /// The calendar day of [time] (local date), in days since 1970-01-01.
  static int dayOf(DateTime time) =>
      DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// The index in [EconomyConfig.dailyPrizes] of today's prize, or `null`
  /// when there is none to claim: already claimed today (or the phone's
  /// date went back before the last claim), or level 1 not won yet.
  Future<int?> todayIndex() async {
    final prizes = economy.dailyPrizes;
    if (prizes.isEmpty) return null;
    final progress = await store.progress();
    if (progress.levelsWon < firstAfterWins) return null;
    final saved = await store.dailyReward();
    final lastDay = saved.lastDay;
    if (lastDay != null && dayOf(_clock()) <= lastDay) return null;
    return saved.claims % prizes.length;
  }

  /// Gives today's prize [factor] times over (2 after an ad) and returns
  /// it; `null` when there is none to claim. The coins and boosters are
  /// saved before the claim, so closing the app in between never loses
  /// them.
  Future<DailyPrize?> claim({int factor = 1}) async {
    final index = await todayIndex();
    if (index == null) return null;
    final prize = economy.dailyPrizes[index].times(factor);
    await store.saveInventory(prize.addTo(await store.inventory()));
    final saved = await store.dailyReward();
    await store.saveDailyReward(
      DailyReward(lastDay: dayOf(_clock()), claims: saved.claims + 1),
    );
    return prize;
  }
}
