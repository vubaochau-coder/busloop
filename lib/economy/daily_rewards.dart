import '../data/daily_reward.dart';
import '../data/game_store.dart';
import '../data/inventory.dart';
import 'daily_prize.dart';
import 'economy_config.dart';
import 'wallet.dart';
import 'wallet_change.dart';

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

  /// The `Inventory.received` source of the daily reward: the day of the
  /// last claim, saved in the same write as its prize.
  static const source = 'daily_reward';

  /// Levels won before the first offer.
  static const firstAfterWins = 1;

  /// The calendar day of [time] (local date), in days since 1970-01-01.
  static int dayOf(DateTime time) =>
      DateTime.utc(time.year, time.month, time.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;

  /// Where the player stands in the round: the days of it already claimed
  /// (0 to 7; 7 when day 7 was claimed today; 0 again after a missed day)
  /// and whether today's prize is still to claim. A phone date set back
  /// before the last claim gives nothing until that day has passed. `null`
  /// before level 1 is won.
  Future<({int claimed, bool canClaim})?> round() async =>
      _round(await wallet.load());

  Future<({int claimed, bool canClaim})?> _round(Inventory inventory) async {
    final length = economy.dailyPrizes.length;
    if (length == 0) return null;
    final progress = await store.progress();
    if (progress.levelsWon < firstAfterWins) return null;
    final saved = await _saved(inventory);
    final lastDay = saved.lastDay;
    final today = dayOf(_clock());
    final canClaim = lastDay == null || today > lastDay;
    final streak = _streak(saved, today);
    final claimed = streak % length;
    final roundDone = !canClaim && streak > 0 && claimed == 0;
    return (claimed: roundDone ? length : claimed, canClaim: canClaim);
  }

  /// The claims so far. If the app closed after the prize was saved but
  /// before the claim was, [inventory] knows of one claim more.
  Future<DailyReward> _saved(Inventory inventory) async {
    final saved = await store.dailyReward();
    final day = inventory.receivedOf(source);
    if (day <= (saved.lastDay ?? 0)) return saved;
    return _claimedOn(saved, day);
  }

  /// The index in [EconomyConfig.dailyPrizes] of today's prize, or `null`
  /// when there is none to claim (see [round]).
  Future<int?> todayIndex() async => _indexOf(await round());

  static int? _indexOf(({int claimed, bool canClaim})? round) =>
      round != null && round.canClaim ? round.claimed : null;

  /// Gives today's prize [factor] times over (2 after an ad) and returns
  /// it; `null` when there is none to claim. Checked and given in one turn
  /// of the [wallet], so a double tap gives it once. The day is noted in
  /// the same save as the prize, so closing the app neither loses it nor
  /// gives it twice.
  Future<DailyPrize?> claim({int factor = 1}) async {
    final today = dayOf(_clock());
    DailyPrize? prize;
    var claimed = const DailyReward();
    await wallet.update((inventory) async {
      final index = _indexOf(await _round(inventory));
      if (index == null) return null;
      claimed = _claimedOn(await _saved(inventory), today);
      final given = prize = economy.dailyPrizes[index].times(factor);
      return WalletChange(
        coins: given.coins,
        boosters: given.boosters,
        received: {source: today},
      );
    }, afterSave: () => store.saveDailyReward(claimed));
    return prize;
  }

  static DailyReward _claimedOn(DailyReward saved, int day) =>
      DailyReward(lastDay: day, claims: _streak(saved, day) + 1);

  /// Days claimed in a row up to [today]: none once a whole day was missed.
  static int _streak(DailyReward saved, int today) {
    final lastDay = saved.lastDay;
    if (lastDay == null || today <= lastDay + 1) return saved.claims;
    return 0;
  }
}
