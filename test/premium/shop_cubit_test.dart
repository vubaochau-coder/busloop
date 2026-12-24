import 'dart:async';

import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/premium.dart';
import 'package:busloop/premium/purchase_gateway.dart';
import 'package:busloop/premium/purchase_outcome.dart';
import 'package:busloop/premium/shop_cubit.dart';
import 'package:busloop/premium/shop_product.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store that delivers every purchase through its stream, like Play.
class FakeGateway implements PurchaseGateway {
  FakeGateway({this.owned = const {}});

  Set<String>? owned;
  final consumableBuys = <String>[];
  final _purchased = StreamController<String>.broadcast();

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<String?> priceOf(String productId) async => '25.000 ₫';

  @override
  Future<Set<String>?> ownedProducts() async => owned;

  @override
  Future<PurchaseOutcome> buy(String productId, {bool consumable = false}) {
    if (consumable) consumableBuys.add(productId);
    _purchased.add(productId);
    return Future.value(PurchaseOutcome.purchased);
  }

  @override
  Stream<String> get purchased => _purchased.stream;

  @override
  void dispose() {}
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('the no-ads pack is restored from the store', () async {
    final store = MemoryGameStore();
    final shop = ShopCubit(
      store: store,
      gateway: FakeGateway(owned: {ShopProduct.premium.id}),
    );
    await shop.initialize();
    expect(shop.adsRemoved, isTrue);
    expect(store.savedPremium.adsRemoved, isTrue);
    expect(shop.state.priceOf(ShopProduct.premium), '25.000 ₫');
  });

  test('a refund takes the no-ads pack back', () async {
    final store = MemoryGameStore(
      savedPremium: const Premium(adsRemoved: true),
    );
    final shop = ShopCubit(
      store: store,
      gateway: FakeGateway(owned: {}),
    );
    await shop.initialize();
    expect(shop.adsRemoved, isFalse);
  });

  test('a store that cannot answer keeps the saved pack', () async {
    final store = MemoryGameStore(
      savedPremium: const Premium(adsRemoved: true),
    );
    final shop = ShopCubit(store: store, gateway: FakeGateway()..owned = null);
    await shop.initialize();
    expect(shop.adsRemoved, isTrue);
  });

  test('booster packs are consumable and saved until claimed', () async {
    final store = MemoryGameStore();
    final gateway = FakeGateway();
    final shop = ShopCubit(store: store, gateway: gateway);
    await shop.initialize();
    await shop.buy(ShopProduct.boosterPack);
    await shop.buy(ShopProduct.boosterPack);
    await settle();
    expect(gateway.consumableBuys, hasLength(2));
    expect(store.savedPremium.unclaimedPacks, 2);
    await shop.claimPacks(2);
    expect(store.savedPremium.unclaimedPacks, 0);
  });

  test('the no-ads pack bought now turns interstitials off', () async {
    final shop = ShopCubit(store: MemoryGameStore(), gateway: FakeGateway());
    await shop.initialize();
    await shop.buy(ShopProduct.premium);
    await settle();
    expect(shop.adsRemoved, isTrue);
  });

  test('buying Premium makes its coins due until claimed', () async {
    final store = MemoryGameStore();
    final shop = ShopCubit(store: store, gateway: FakeGateway());
    await shop.initialize();
    await shop.buy(ShopProduct.premium);
    await settle();
    expect(store.savedPremium.coinsDue, isTrue);
    await shop.claimPremiumCoins();
    expect(store.savedPremium.coinsDue, isFalse);
    await shop.buy(ShopProduct.premium);
    await settle();
    expect(store.savedPremium.coinsDue, isFalse, reason: 'given once');
  });

  test('a restored Premium gives no coins', () async {
    final store = MemoryGameStore();
    final shop = ShopCubit(
      store: store,
      gateway: FakeGateway(owned: {ShopProduct.premium.id}),
    );
    await shop.initialize();
    expect(store.savedPremium.adsRemoved, isTrue);
    expect(store.savedPremium.coinsDue, isFalse);
  });
}
