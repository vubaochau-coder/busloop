import 'package:busloop/data/weekly_deals.dart';
import 'package:busloop/economy/wallet.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/economy/coin_buy_result.dart';
import 'package:busloop/economy/coin_item.dart';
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
    shop = CoinShop(
      store: store,
      wallet: Wallet(store),
      economy: economy,
      clock: () => now,
    );
  });

  int week(DateTime time) => CoinShop.weekOf(DailyRewards.dayOf(time));

  test('the items, their boosters and prices', () {
    expect(CoinItem.crane.boostersIn(economy), {crane: 1});
    expect(CoinItem.crane.priceIn(economy), 100);
    expect(CoinItem.crane.discountIn(economy), 0);
    expect(CoinItem.recolorCombo.boostersIn(economy), {recolor: 3});
    expect(CoinItem.recolorCombo.priceIn(economy), 270);
    expect(CoinItem.recolorCombo.discountIn(economy), 10);
    expect(CoinItem.weeklyPack.boostersIn(economy), {crane: 1, recolor: 1});
    expect(CoinItem.weeklyPack.priceIn(economy), 100);
    expect(CoinItem.weeklyPack.discountIn(economy), 50);
  });

  test('weeks run from Monday to Sunday', () {
    final monday = week(DateTime(2026, 12, 21));
    expect(week(DateTime(2026, 12, 27, 23, 59)), monday);
    expect(week(DateTime(2026, 12, 28)), monday + 1);
    expect(week(DateTime(2026, 12, 20)), monday - 1);
  });

  test('a single booster costs its price', () async {
    expect(await shop.buy(CoinItem.crane), CoinBuyResult.bought);
    expect(store.savedInventory.coins, 900);
    expect(store.savedInventory.countOf(crane), 1);
  });

  test('a combo gives three of a kind', () async {
    expect(await shop.buy(CoinItem.recolorCombo), CoinBuyResult.bought);
    expect(store.savedInventory.coins, 730);
    expect(store.savedInventory.countOf(recolor), 3);
  });

  test('short of coins nothing changes', () async {
    store.savedInventory = const Inventory(coins: 99);
    expect(await shop.buy(CoinItem.weeklyPack), CoinBuyResult.notEnoughCoins);
    expect(store.savedInventory, const Inventory(coins: 99));
    expect(store.savedWeeklyDeals.boughtWeek, isNull);
  });

  test('the weekly pack sells once a week', () async {
    expect(await shop.weeklyOpen(), isTrue);
    expect(await shop.buy(CoinItem.weeklyPack), CoinBuyResult.bought);
    expect(store.savedInventory.coins, 900);
    expect(store.savedInventory.countOf(crane), 1);
    expect(store.savedInventory.countOf(recolor), 1);
    expect(await shop.weeklyOpen(), isFalse);
    expect(await shop.buy(CoinItem.weeklyPack), CoinBuyResult.notThisWeek);
    expect(store.savedInventory.coins, 900);
    // Thursday: Monday is in 4 days.
    expect(await shop.weeklyWait(), 4);
  });

  test('two taps at once buy the weekly pack once', () async {
    final results = await Future.wait([
      shop.buy(CoinItem.weeklyPack),
      shop.buy(CoinItem.weeklyPack),
    ]);
    expect(results, [CoinBuyResult.bought, CoinBuyResult.notThisWeek]);
    expect(
      store.savedInventory.coins,
      1000 - CoinItem.weeklyPack.priceIn(economy),
    );
  });

  test('app closed right after the pack was saved: still bought', () async {
    await shop.buy(CoinItem.weeklyPack);
    store.savedWeeklyDeals = const WeeklyDeals();
    final again = CoinShop(
      store: store,
      wallet: Wallet(store),
      economy: economy,
      clock: () => now,
    );
    expect(await again.weeklyOpen(), isFalse);
    expect(await again.buy(CoinItem.weeklyPack), CoinBuyResult.notThisWeek);
  });

  test('the pack opens again on Monday', () async {
    await shop.buy(CoinItem.weeklyPack);
    now = DateTime(2026, 12, 27, 23, 59);
    expect(await shop.weeklyWait(), 1);
    now = DateTime(2026, 12, 28, 0, 1);
    expect(await shop.weeklyOpen(), isTrue);
    expect(await shop.buy(CoinItem.weeklyPack), CoinBuyResult.bought);
  });

  test('setting the clock back gives no extra pack', () async {
    await shop.buy(CoinItem.weeklyPack);
    now = DateTime(2026, 12, 10);
    expect(await shop.buy(CoinItem.weeklyPack), CoinBuyResult.notThisWeek);
    expect(store.savedInventory.countOf(crane), 1);
  });

  test(
    'a pack bought with the clock ahead holds until that week is over',
    () async {
      now = DateTime(2027, 1, 6);
      await shop.buy(CoinItem.weeklyPack);
      // Back to the real date: two weeks early, nothing to buy.
      now = DateTime(2026, 12, 24, 9);
      expect(await shop.buy(CoinItem.weeklyPack), CoinBuyResult.notThisWeek);
      expect(await shop.weeklyWait(), 18);
      now = DateTime(2027, 1, 11);
      expect(await shop.buy(CoinItem.weeklyPack), CoinBuyResult.bought);
      expect(store.savedInventory.countOf(crane), 2);
    },
  );
}
