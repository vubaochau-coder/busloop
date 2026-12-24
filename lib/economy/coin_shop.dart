import '../data/game_store.dart';
import '../engine/commands/booster_kind.dart';
import 'coin_buy_result.dart';
import 'coin_offer.dart';
import 'daily_rewards.dart';
import 'economy_config.dart';

/// The coin shop (roadmap 10): boosters bought with coins, as [CoinOffer]s.
///
/// The weekly deal of a kind can be bought once per calendar week of the
/// phone (Monday to Sunday). The game is offline, so the clock can be
/// moved: a week before the one of the last weekly deal gives nothing, and
/// a deal bought in a future week holds every week up to it. Moving the
/// clock ahead only borrows a deal from a later week, never adds one.
final class CoinShop {
  CoinShop({
    required this.store,
    required this.economy,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final GameStore store;
  final EconomyConfig economy;
  final DateTime Function() _clock;

  /// The calendar week of [day] (see [DailyRewards.dayOf]), weeks starting
  /// on Monday: 1970-01-01 was a Thursday.
  static int weekOf(int day) => (day + 3) ~/ 7;

  int get _today => DailyRewards.dayOf(_clock());

  /// Days until the weekly deal of [kind] can be bought again; 0 when it
  /// can be bought now.
  Future<int> weeklyWait(BoosterKind kind) async {
    final bought = (await store.weeklyDeals()).boughtWeek[kind];
    if (bought == null || weekOf(_today) > bought) return 0;
    // The Monday after the week of the last deal, in days since 1970.
    final nextMonday = (bought + 1) * 7 - 3;
    return nextMonday - _today;
  }

  /// Whether some weekly deal can be bought now (the red dot on the shop).
  Future<bool> weeklyOpen() async {
    for (final kind in BoosterKind.values) {
      if (await weeklyWait(kind) == 0) return true;
    }
    return false;
  }

  /// Buys [offer] for [kind] when there are coins enough (and, for the
  /// weekly deal, it is open). The weekly deal is marked bought before the
  /// coins and boosters change hands, so closing the app in between never
  /// gives it twice.
  Future<CoinBuyResult> buy(CoinOffer offer, BoosterKind kind) async {
    final price = offer.priceIn(economy);
    final inventory = await store.inventory();
    if (inventory.coins < price) return CoinBuyResult.notEnoughCoins;
    if (offer == CoinOffer.weekly) {
      if (await weeklyWait(kind) > 0) return CoinBuyResult.notThisWeek;
      final deals = await store.weeklyDeals();
      await store.saveWeeklyDeals(deals.bought(kind, weekOf(_today)));
    }
    await store.saveInventory(
      inventory
          .copyWith(coins: inventory.coins - price)
          .withBooster(kind, offer.countIn(economy)),
    );
    return CoinBuyResult.bought;
  }
}
