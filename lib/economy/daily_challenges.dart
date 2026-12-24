import '../data/game_store.dart';
import '../data/inventory.dart';
import '../engine/level/daily_level.dart';
import 'challenge_month.dart';
import 'daily_rewards.dart';
import 'economy_config.dart';
import 'wallet.dart';
import 'wallet_change.dart';

/// The daily challenge (roadmap 9): a level of its own for every calendar
/// day of the phone, [EconomyConfig.challengeCoins] coins for each day
/// solved, missed days of the month playable later. The days solved of a
/// month are bits of `Inventory.received` (`daily_challenge_<yyyymm>`,
/// bit `n - 1` for day `n`), saved with their coins in one write: a star
/// never comes without its coins, nor its coins twice.
final class DailyChallenges {
  DailyChallenges({
    required this.store,
    required this.wallet,
    required this.economy,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final GameStore store;
  final Wallet wallet;
  final EconomyConfig economy;
  final DateTime Function() _clock;

  /// The start of the `Inventory.received` key of a month.
  static const sourcePrefix = 'daily_challenge_';

  /// The `Inventory.received` key of [month] of [year].
  static String sourceOf(int year, int month) =>
      '$sourcePrefix${year * 100 + month}';

  /// The level number of day [day] of [month] of [year].
  static int levelNumberOf(int year, int month, int day) =>
      DailyLevel.levelNumberOf(DailyRewards.dayOf(DateTime(year, month, day)));

  /// Whether the challenge is open: the player has reached
  /// [EconomyConfig.challengeLevel].
  Future<bool> isOpen() async =>
      (await store.progress()).levelNumber >= economy.challengeLevel;

  /// This month as saved; [closed] when the phone's date is set back
  /// before a day already solved.
  Future<ChallengeMonth> thisMonth() async =>
      _monthOf(await wallet.load(), _clock());

  ChallengeMonth _monthOf(Inventory inventory, DateTime now) {
    final bits = inventory.receivedOf(sourceOf(now.year, now.month));
    return ChallengeMonth(
      year: now.year,
      month: now.month,
      today: now.day,
      solved: _days(bits),
      closed: _latestSolved(inventory) > _stamp(now.year, now.month, now.day),
    );
  }

  /// This month and every month with a day solved, the latest first.
  Future<List<ChallengeMonth>> months() async {
    final inventory = await wallet.load();
    final now = _clock();
    final found = <ChallengeMonth>[];
    for (final e in inventory.received.entries) {
      final key = _monthKey(e.key);
      if (key == null || e.value == 0) continue;
      final year = key ~/ 100;
      final month = key % 100;
      final current = year == now.year && month == now.month;
      found.add(
        current
            ? _monthOf(inventory, now)
            : ChallengeMonth(
                year: year,
                month: month,
                today: 32,
                solved: _days(e.value),
              ),
      );
    }
    if (!found.any((m) => m.year == now.year && m.month == now.month)) {
      found.add(_monthOf(inventory, now));
    }
    found.sort((a, b) => (b.year * 100 + b.month) - (a.year * 100 + a.month));
    return found;
  }

  /// Marks [day] of this month solved and gives its coins, in one save.
  /// Returns the coins given: 0 when the day was already solved, is still
  /// to come or the challenge is [ChallengeMonth.closed].
  Future<int> solve(int day) async {
    final now = _clock();
    final source = sourceOf(now.year, now.month);
    var given = 0;
    await wallet.update((inventory) {
      final month = _monthOf(inventory, now);
      if (month.closed || day < 1 || day > month.today) return null;
      if (day > month.days || month.isSolved(day)) return null;
      given = economy.challengeCoins;
      final bits = inventory.receivedOf(source) | (1 << (day - 1));
      return WalletChange(coins: given, received: {source: bits});
    });
    return given;
  }

  static Set<int> _days(int bits) => {
    for (var day = 1; day <= 31; day++)
      if (bits & (1 << (day - 1)) != 0) day,
  };

  /// `yyyymm` of a month key, or null for another source.
  static int? _monthKey(String source) {
    if (!source.startsWith(sourcePrefix)) return null;
    final key = int.tryParse(source.substring(sourcePrefix.length));
    if (key == null || key % 100 < 1 || key % 100 > 12) return null;
    return key;
  }

  static int _stamp(int year, int month, int day) =>
      (year * 100 + month) * 100 + day;

  /// `yyyymmdd` of the latest day ever solved, or 0.
  static int _latestSolved(Inventory inventory) {
    var latest = 0;
    for (final e in inventory.received.entries) {
      final key = _monthKey(e.key);
      if (key == null || e.value == 0) continue;
      final last = _days(e.value).reduce((a, b) => a > b ? a : b);
      final stamp = key * 100 + last;
      if (stamp > latest) latest = stamp;
    }
    return latest;
  }
}
