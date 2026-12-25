import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/economy/skin_buy_result.dart';
import 'package:busloop/economy/skin_shop.dart';
import 'package:busloop/economy/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const economy = EconomyConfig();
  late MemoryGameStore store;
  late Wallet wallet;
  late SkinShop shop;

  void openWith(int coins) {
    store = MemoryGameStore(savedInventory: Inventory(coins: coins));
    wallet = Wallet(store);
    shop = SkinShop(wallet: wallet, economy: economy);
  }

  test('the skins and their prices', () {
    expect(SkinShop.skins, [BusSkin.city, BusSkin.rocket, BusSkin.raceCar]);
    expect(economy.skinPriceOf(BusSkin.city), 0);
    expect(economy.skinPriceOf(BusSkin.rocket), 1200);
    expect(economy.skinPriceOf(BusSkin.raceCar), 1500);
    expect(BusSkin.rocket.source, 'bus_skin_rocket');
  });

  test('buying takes the coins and keeps the skin in one write', () async {
    openWith(2000);
    expect(await shop.buy(BusSkin.rocket), SkinBuyResult.bought);
    final saved = store.savedInventory;
    expect(saved.coins, 800);
    expect(SkinShop.owns(saved, BusSkin.rocket), isTrue);
    expect(SkinShop.owns(saved, BusSkin.raceCar), isFalse);
  });

  test('a skin owned is not charged again', () async {
    openWith(2000);
    await shop.buy(BusSkin.rocket);
    expect(await shop.buy(BusSkin.rocket), SkinBuyResult.alreadyOwned);
    expect(wallet.inventory.coins, 800);
  });

  test('the city skin is free and always owned', () async {
    openWith(0);
    expect(SkinShop.owns(const Inventory(), BusSkin.city), isTrue);
    expect(await shop.buy(BusSkin.city), SkinBuyResult.alreadyOwned);
  });

  test('too few coins buys nothing', () async {
    openWith(1499);
    expect(await shop.buy(BusSkin.raceCar), SkinBuyResult.notEnoughCoins);
    expect(wallet.inventory.coins, 1499);
    expect(SkinShop.owns(wallet.inventory, BusSkin.raceCar), isFalse);
  });

  test('buses wear the skin picked only when it is owned', () {
    const owner = Inventory(received: {'bus_skin_rocket': 1});
    expect(SkinShop.worn(owner, 'rocket'), BusSkin.rocket);
    expect(SkinShop.worn(owner, 'raceCar'), BusSkin.city);
    expect(SkinShop.worn(owner, 'spaceship'), BusSkin.city);
    expect(SkinShop.worn(owner, null), BusSkin.city);
  });
}
