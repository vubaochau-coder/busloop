import 'dart:math';

import '../data/game_store.dart';
import '../data/inventory.dart';
import '../data/weekly_deals.dart';
import 'coin_buy_result.dart';
import 'coin_item.dart';
import 'daily_rewards.dart';
import 'economy_config.dart';
import 'wallet.dart';
import 'wallet_change.dart';

/// The coin shop (roadmap 10): boosters bought with coins, as [CoinItem]s.
///
/// The weekly pack can be bought once per calendar week of the phone
/// (Monday to Sunday). The game is offline, so the clock can be moved: a
/// week before the one of the last pack gives nothing, and a pack bought
/// in a future week holds every week up to it. Moving the clock ahead only
/// borrows the pack of a later week, never adds one.
final class CoinShop {
  CoinShop({
    required this.store,
    required this.wallet,
    required this.economy,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// The `Inventory.received` source of the weekly pack: the week of the
  /// last one, saved in the same write as its coins and boosters.
  static const weeklySource = 'weekly_pack';

  final GameStore store;
  final Wallet wallet;
  final EconomyConfig economy;
  final DateTime Function() _clock;

  /// The calendar week of [day] (see [DailyRewards.dayOf]), weeks starting
  /// on Monday: 1970-01-01 was a Thursday.
  static int weekOf(int day) => (day + 3) ~/ 7;

  int get _today => DailyRewards.dayOf(_clock());

  /// Days until the weekly pack can be bought again; 0 when it can be
  /// bought now.
  Future<int> weeklyWait() async => _weeklyWait(await wallet.load());

  /// The week bought is the later of the inventory's and the shop box's
  /// (the only one in older saves, behind if the app closed in between).
  Future<int> _weeklyWait(Inventory inventory) async {
    final bought = max(
      (await store.weeklyDeals()).boughtWeek ?? 0,
      inventory.receivedOf(weeklySource),
    );
    if (weekOf(_today) > bought) return 0;
    // The Monday after the week of the last pack, in days since 1970.
    final nextMonday = (bought + 1) * 7 - 3;
    return nextMonday - _today;
  }

  /// Whether the weekly pack can be bought now (the red dot on the shop).
  Future<bool> weeklyOpen() async => await weeklyWait() == 0;

  /// Buys [item] when there are coins enough (and, for the weekly pack,
  /// it is open this week). The weekly pack is noted in the same save as
  /// the coins and boosters: closing the app never gives it twice, nor
  /// marks it bought without giving it.
  Future<CoinBuyResult> buy(CoinItem item) async {
    final price = item.priceIn(economy);
    final week = weekOf(_today);
    var result = CoinBuyResult.notEnoughCoins;
    await wallet.update(
      (inventory) async {
        if (inventory.coins < price) return null;
        if (item.weekly && await _weeklyWait(inventory) > 0) {
          result = CoinBuyResult.notThisWeek;
          return null;
        }
        result = CoinBuyResult.bought;
        return WalletChange(
          coins: -price,
          boosters: item.boostersIn(economy),
          received: {if (item.weekly) weeklySource: week},
        );
      },
      afterSave: item.weekly
          ? () => store.saveWeeklyDeals(WeeklyDeals(boughtWeek: week))
          : null,
    );
    return result;
  }
}
