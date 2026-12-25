import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/economy/passenger_skin.dart';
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

  test('the passenger skins and their prices', () {
    expect(SkinShop.passengerSkins, [
      PassengerSkin.classic,
      PassengerSkin.astronaut,
      PassengerSkin.racer,
    ]);
    expect(economy.skinPriceOf(PassengerSkin.classic), 0);
    expect(economy.skinPriceOf(PassengerSkin.astronaut), 800);
    expect(economy.skinPriceOf(PassengerSkin.racer), 800);
    expect(PassengerSkin.racer.source, 'passenger_skin_racer');
  });

  test('a passenger skin is bought with coins in one write', () async {
    openWith(1000);
    expect(await shop.buy(PassengerSkin.astronaut), SkinBuyResult.bought);
    final saved = store.savedInventory;
    expect(saved.coins, 200);
    expect(saved.receivedOf('passenger_skin_astronaut'), 1);
    expect(SkinShop.owns(saved, PassengerSkin.racer), isFalse);
    expect(await shop.buy(PassengerSkin.racer), SkinBuyResult.notEnoughCoins);
    expect(await shop.buy(PassengerSkin.astronaut), SkinBuyResult.alreadyOwned);
    expect(wallet.inventory.coins, 200);
  });

  test('the classic passenger is free and always owned', () async {
    openWith(0);
    expect(SkinShop.owns(const Inventory(), PassengerSkin.classic), isTrue);
    expect(await shop.buy(PassengerSkin.classic), SkinBuyResult.alreadyOwned);
  });

  test('passengers wear the skin picked only when it is owned', () {
    const owner = Inventory(received: {'passenger_skin_racer': 1});
    expect(SkinShop.passengerWorn(owner, 'racer'), PassengerSkin.racer);
    expect(SkinShop.passengerWorn(owner, 'astronaut'), PassengerSkin.classic);
    expect(SkinShop.passengerWorn(owner, 'pirate'), PassengerSkin.classic);
    expect(SkinShop.passengerWorn(owner, null), PassengerSkin.classic);
    // A bus skin of the same name is not a passenger skin.
    const busOwner = Inventory(received: {'bus_skin_racer': 1});
    expect(SkinShop.passengerWorn(busOwner, 'racer'), PassengerSkin.classic);
  });
}
