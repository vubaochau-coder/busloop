import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/economy/coin_buy_result.dart';
import 'package:busloop/economy/coin_offer.dart';
import 'package:busloop/economy/coin_shop.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const crane = BoosterKind.crane;
  const recolor = BoosterKind.recolor;
  const economy = EconomyConfig();
  late MemoryGameStore store;
  late DateTime now;
  late CoinShop shop;

  setUp(() {
    store = MemoryGameStore(savedInventory: const Inventory(coins: 1000));
    // A Thursday.
    now = DateTime(2026, 12, 24, 9);
    shop = CoinShop(store: store, economy: economy, clock: () => now);
  });

  int week(DateTime time) => CoinShop.weekOf(DailyRewards.dayOf(time));

  test('the offers and their prices', () {
    expect(CoinOffer.single.priceIn(economy), 100);
    expect(CoinOffer.combo.countIn(economy), 3);
    expect(CoinOffer.combo.priceIn(economy), 270);
    expect(CoinOffer.combo.discountIn(economy), 10);
    expect(CoinOffer.weekly.countIn(economy), 1);
    expect(CoinOffer.weekly.priceIn(economy), 50);
    expect(CoinOffer.weekly.discountIn(economy), 50);
    expect(CoinOffer.single.discountIn(economy), 0);
  });

  test('weeks run from Monday to Sunday', () {
    final monday = week(DateTime(2026, 12, 21));
    expect(week(DateTime(2026, 12, 27, 23, 59)), monday);
    expect(week(DateTime(2026, 12, 28)), monday + 1);
    expect(week(DateTime(2026, 12, 20)), monday - 1);
  });

  test('a single booster costs its price', () async {
    expect(await shop.buy(CoinOffer.single, crane), CoinBuyResult.bought);
    expect(store.savedInventory.coins, 900);
    expect(store.savedInventory.countOf(crane), 1);
  });

  test('a combo gives three of a kind', () async {
    expect(await shop.buy(CoinOffer.combo, recolor), CoinBuyResult.bought);
    expect(store.savedInventory.coins, 730);
    expect(store.savedInventory.countOf(recolor), 3);
  });

  test('short of coins nothing changes', () async {
    store.savedInventory = const Inventory(coins: 269);
    expect(
      await shop.buy(CoinOffer.combo, crane),
      CoinBuyResult.notEnoughCoins,
    );
    expect(store.savedInventory, const Inventory(coins: 269));
    expect(store.savedWeeklyDeals.boughtWeek, isEmpty);
  });

  test('the weekly deal of each kind sells once a week', () async {
    expect(await shop.weeklyOpen(), isTrue);
    expect(await shop.buy(CoinOffer.weekly, crane), CoinBuyResult.bought);
    expect(store.savedInventory.coins, 950);
    expect(store.savedInventory.countOf(crane), 1);
    expect(await shop.buy(CoinOffer.weekly, crane), CoinBuyResult.notThisWeek);
    expect(store.savedInventory.coins, 950);
    // Thursday: Monday is in 4 days.
    expect(await shop.weeklyWait(crane), 4);
    expect(await shop.weeklyWait(recolor), 0);
    expect(await shop.weeklyOpen(), isTrue);
    expect(await shop.buy(CoinOffer.weekly, recolor), CoinBuyResult.bought);
    expect(await shop.weeklyOpen(), isFalse);
  });

  test('the deal opens again on Monday', () async {
    await shop.buy(CoinOffer.weekly, crane);
    now = DateTime(2026, 12, 27, 23, 59);
    expect(await shop.weeklyWait(crane), 1);
    now = DateTime(2026, 12, 28, 0, 1);
    expect(await shop.weeklyWait(crane), 0);
    expect(await shop.buy(CoinOffer.weekly, crane), CoinBuyResult.bought);
  });

  test('setting the clock back gives no extra deal', () async {
    await shop.buy(CoinOffer.weekly, crane);
    now = DateTime(2026, 12, 10);
    expect(await shop.buy(CoinOffer.weekly, crane), CoinBuyResult.notThisWeek);
    expect(store.savedInventory.countOf(crane), 1);
  });

  test(
    'a deal bought with the clock ahead holds until that week is over',
    () async {
      now = DateTime(2027, 1, 6);
      await shop.buy(CoinOffer.weekly, crane);
      // Back to the real date: two weeks early, nothing to buy.
      now = DateTime(2026, 12, 24, 9);
      expect(
        await shop.buy(CoinOffer.weekly, crane),
        CoinBuyResult.notThisWeek,
      );
      expect(await shop.weeklyWait(crane), 18);
      now = DateTime(2027, 1, 11);
      expect(await shop.buy(CoinOffer.weekly, crane), CoinBuyResult.bought);
      expect(store.savedInventory.countOf(crane), 2);
    },
  );
}
