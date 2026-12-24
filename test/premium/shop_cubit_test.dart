import 'dart:async';

import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/premium.dart';
import 'package:busloop/premium/purchase_gateway.dart';
import 'package:busloop/premium/purchase_outcome.dart';
import 'package:busloop/premium/shop_cubit.dart';
import 'package:busloop/premium/shop_product.dart';
import 'package:busloop/premium/store_purchase.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store that delivers every purchase through its stream, like Play, and
/// keeps offering it until it is finished.
class FakeGateway implements PurchaseGateway {
  FakeGateway({Set<String> owned = const {}})
    : owned = [
        for (final id in owned)
          StorePurchase(productId: id, token: 'old-$id', finished: true),
      ];

  /// `null`: the store cannot answer.
  List<StorePurchase>? owned;
  final consumableBuys = <String>[];

  /// What the shop did with purchases, in order.
  final finished = <String>[];
  bool finishFails = false;
  int _count = 0;
  final _purchased = StreamController<StorePurchase>.broadcast();

  void report(StorePurchase purchase) => _purchased.add(purchase);

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<String?> priceOf(String productId) async => '25.000 ₫';

  @override
  Future<List<StorePurchase>?> ownedPurchases() async =>
      owned == null ? null : [...owned!];

  @override
  Future<PurchaseOutcome> buy(String productId, {bool consumable = false}) {
    if (consumable) consumableBuys.add(productId);
    final purchase = StorePurchase(
      productId: productId,
      token: 'token-${++_count}',
    );
    owned?.add(purchase);
    _purchased.add(purchase);
    return Future.value(PurchaseOutcome.purchased);
  }

  @override
  Stream<StorePurchase> get purchased => _purchased.stream;

  @override
  Future<void> finish(
    StorePurchase purchase, {
    required bool consumable,
  }) async {
    if (finishFails) throw StateError('offline');
    finished.add(purchase.token);
    if (consumable) owned?.removeWhere((p) => p.token == purchase.token);
  }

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

  test('booster packs are consumable and counted, never down', () async {
    final store = MemoryGameStore();
    final gateway = FakeGateway();
    final shop = ShopCubit(store: store, gateway: gateway);
    await shop.initialize();
    await shop.buy(ShopProduct.boosterPack);
    await shop.buy(ShopProduct.boosterPack);
    await settle();
    expect(gateway.consumableBuys, hasLength(2));
    expect(store.savedPremium.packsBought, 2);
  });

  test('the no-ads pack bought now turns interstitials off', () async {
    final shop = ShopCubit(store: MemoryGameStore(), gateway: FakeGateway());
    await shop.initialize();
    await shop.buy(ShopProduct.premium);
    await settle();
    expect(shop.adsRemoved, isTrue);
  });

  test('buying Premium earns its coins once', () async {
    final store = MemoryGameStore();
    final shop = ShopCubit(store: store, gateway: FakeGateway());
    await shop.initialize();
    await shop.buy(ShopProduct.premium);
    await settle();
    expect(store.savedPremium.premiumCoinGifts, 1);
    await shop.buy(ShopProduct.premium);
    await settle();
    expect(store.savedPremium.premiumCoinGifts, 1, reason: 'already owned');
  });

  test('a restored Premium gives no coins', () async {
    final store = MemoryGameStore();
    final shop = ShopCubit(
      store: store,
      gateway: FakeGateway(owned: {ShopProduct.premium.id}),
    );
    await shop.initialize();
    expect(store.savedPremium.adsRemoved, isTrue);
    expect(store.savedPremium.premiumCoinGifts, 0);
  });

  group('a purchase paid for is never lost nor counted twice', () {
    const pack = StorePurchase(productId: 'booster_pack', token: 'p1');

    test('finished with the store only once saved', () async {
      final store = MemoryGameStore();
      final gateway = _CheckingGateway(store);
      final shop = ShopCubit(store: store, gateway: gateway);
      await shop.initialize();
      await shop.buy(ShopProduct.boosterPack);
      await settle();
      expect(gateway.finished, ['token-1']);
      expect(gateway.packsWhenFinished, [1]);
    });

    test('paid, app closed before saving: given on the next start', () async {
      final store = MemoryGameStore();
      final gateway = FakeGateway()..owned = [pack];
      await ShopCubit(store: store, gateway: gateway).initialize();
      expect(store.savedPremium.packsBought, 1);
      expect(gateway.finished, ['p1']);
      expect(gateway.owned, isEmpty);
    });

    test('saved, app closed before finishing: finished, not again', () async {
      final store = MemoryGameStore();
      final gateway = FakeGateway()
        ..owned = [pack]
        ..finishFails = true;
      await ShopCubit(store: store, gateway: gateway).initialize();
      expect(store.savedPremium.packsBought, 1);
      gateway.finishFails = false;
      await ShopCubit(store: store, gateway: gateway).initialize();
      expect(store.savedPremium.packsBought, 1);
      expect(gateway.finished, ['p1']);
    });

    test('reported many times at once: counted once', () async {
      final store = MemoryGameStore();
      final gateway = FakeGateway();
      final shop = ShopCubit(store: store, gateway: gateway);
      await shop.initialize();
      gateway.owned = [pack];
      gateway
        ..report(pack)
        ..report(pack);
      await shop.refresh();
      await settle();
      expect(store.savedPremium.packsBought, 1);
    });

    test('Premium paid, app closed: owned with its coins', () async {
      final store = MemoryGameStore();
      final gateway = FakeGateway()
        ..owned = [const StorePurchase(productId: 'remove_ads', token: 'v1')];
      await ShopCubit(store: store, gateway: gateway).initialize();
      await ShopCubit(store: store, gateway: gateway).initialize();
      expect(store.savedPremium.adsRemoved, isTrue);
      expect(store.savedPremium.premiumCoinGifts, 1);
    });

    test('unreadable purchases do not swallow the next pack', () async {
      final store = MemoryGameStore(
        savedInventory: const Inventory(received: {'booster_pack': 3}),
      );
      final shop = ShopCubit(store: store, gateway: FakeGateway());
      await shop.initialize();
      await shop.buy(ShopProduct.boosterPack);
      await settle();
      expect(store.savedPremium.packsBought, 4);
    });
  });
}

/// Notes how many packs were saved when a purchase was finished.
class _CheckingGateway extends FakeGateway {
  _CheckingGateway(this.store);

  final MemoryGameStore store;
  final packsWhenFinished = <int>[];

  @override
  Future<void> finish(StorePurchase purchase, {required bool consumable}) {
    packsWhenFinished.add(store.savedPremium.packsBought);
    return super.finish(purchase, consumable: consumable);
  }
}
