import '../data/daily_reward.dart';
import '../data/game_store.dart';
import 'daily_prize.dart';
import 'economy_config.dart';
import 'wallet.dart';

/// The daily reward (roadmap 10): one prize per calendar day of the phone,
/// going round [EconomyConfig.dailyPrizes], the best ones last. A streak:
/// missing a day starts the round over at day 1. Offered once level 1 is
/// won, so a first launch goes straight to play.
final class DailyRewards {
  DailyRewards({
    required this.store,
    required this.wallet,
    required this.economy,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final GameStore store;
  final Wallet wallet;
  final EconomyConfig economy;
  final DateTime Function() _clock;

  /// Levels won before the first offer.
  static const firstAfterWins = 1;

  /// The calendar day of [time] (local date), in days since 1970-01-01.
  static int dayOf(DateTime time) =>
      DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// Where the player stands in the round: the days of it already claimed
  /// (0 to 7; 7 when day 7 was claimed today; 0 again after a missed day)
  /// and whether today's prize is still to claim. A phone date set back before the last claim gives
  /// nothing until that day has passed. `null` before level 1 is won.
  Future<({int claimed, bool canClaim})?> round() async {
    final length = economy.dailyPrizes.length;
    if (length == 0) return null;
    final progress = await store.progress();
    if (progress.levelsWon < firstAfterWins) return null;
    final saved = await store.dailyReward();
    final lastDay = saved.lastDay;
    final today = dayOf(_clock());
    final canClaim = lastDay == null || today > lastDay;
    final streak = _streak(saved, today);
    final claimed = streak % length;
    final roundDone = !canClaim && streak > 0 && claimed == 0;
    return (claimed: roundDone ? length : claimed, canClaim: canClaim);
  }

  /// The index in [EconomyConfig.dailyPrizes] of today's prize, or `null`
  /// when there is none to claim (see [round]).
  Future<int?> todayIndex() async {
    final round = await this.round();
    return round != null && round.canClaim ? round.claimed : null;
  }

  /// Gives today's prize [factor] times over (2 after an ad) and returns
  /// it; `null` when there is none to claim. Checked and given in one turn
  /// of the [wallet], so a double tap gives it once. The coins and boosters
  /// are saved before the claim, so closing the app in between never loses
  /// them.
  Future<DailyPrize?> claim({int factor = 1}) async {
    DailyPrize? prize;
    await wallet.update(
      (_) async {
        final index = await todayIndex();
        if (index == null) return null;
        return (prize = economy.dailyPrizes[index].times(factor)).change;
      },
      afterSave: () async {
        final saved = await store.dailyReward();
        final today = dayOf(_clock());
        await store.saveDailyReward(
          DailyReward(lastDay: today, claims: _streak(saved, today) + 1),
        );
      },
    );
    return prize;
  }

  /// Days claimed in a row up to [today]: none once a whole day was missed.
  static int _streak(DailyReward saved, int today) {
    final lastDay = saved.lastDay;
    if (lastDay == null || today <= lastDay + 1) return saved.claims;
    return 0;
  }
}
