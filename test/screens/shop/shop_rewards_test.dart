import 'package:busloop/app_services.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/premium.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/premium/purchase_sources.dart';
import 'package:busloop/premium/shop_cubit.dart';
import 'package:busloop/premium/shop_product.dart';
import 'package:busloop/screens/shop/shop_rewards.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../premium/shop_cubit_test.dart' show FakeGateway, settle;

Future<AppServices> _services(MemoryGameStore store) async {
  final shop = ShopCubit(store: store, gateway: FakeGateway()..owned = null);
  await shop.initialize();
  return AppServices(store: store, shop: shop);
}

void main() {
  test('adds booster packs and the Premium coins once', () async {
    final store = MemoryGameStore(
      savedInventory: const Inventory(coins: 20),
      savedPremium: const Premium(
        adsRemoved: true,
        premiumCoinGifts: 1,
        packsBought: 2,
      ),
    );
    final services = await _services(store);
    expect(await ShopRewards.claim(services), 500 + 2 * 300);
    expect(store.savedInventory.coins, 20 + 500 + 600);
    for (final kind in BoosterKind.values) {
      expect(store.savedInventory.countOf(kind), 6);
    }
    expect(store.savedInventory.receivedOf(PurchaseSources.premiumCoins), 1);
    expect(store.savedInventory.receivedOf(PurchaseSources.packs), 2);
    expect(await ShopRewards.claim(services), 0);
    expect(store.savedInventory.coins, 20 + 500 + 600);
  });

  test('calls made at once add the pack only once', () async {
    final store = MemoryGameStore(savedPremium: const Premium(packsBought: 1));
    final services = await _services(store);
    final got = await Future.wait([
      ShopRewards.claim(services),
      ShopRewards.claim(services),
      ShopRewards.claim(services),
    ]);
    expect(got..sort(), [0, 0, 300], reason: 'one of them adds it');
    expect(store.savedInventory.coins, 300);
    expect(store.savedInventory.receivedOf(PurchaseSources.packs), 1);
  });

  test('a pack bought is added as soon as it is delivered', () async {
    final store = MemoryGameStore();
    final services = await _services(store);
    final shop = services.shop!;
    final sub = shop.stream.listen((_) => ShopRewards.claim(services));
    // As many screens following the shop at once as there can be.
    final sub2 = shop.stream.listen((_) => ShopRewards.claim(services));
    await shop.buy(ShopProduct.boosterPack);
    for (var i = 0; i < 5; i++) {
      await settle();
    }
    await sub.cancel();
    await sub2.cancel();
    expect(store.savedInventory.coins, 300);
    expect(store.savedInventory.receivedOf(PurchaseSources.packs), 1);
  });

  testWidgets('the shop shows the pack coins right after buying it', (
    tester,
  ) async {
    final store = MemoryGameStore(savedInventory: const Inventory(coins: 50));
    final services = (await tester.runAsync(() => _services(store)))!;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ShopScreen(services: services),
      ),
    );
    await tester.runAsync(settle);
    await tester.pump();
    final wallet = find.byKey(const ValueKey('shop-wallet'));
    expect(
      find.descendant(of: wallet, matching: find.text('50')),
      findsOneWidget,
    );
    await tester.runAsync(() => services.shop!.buy(ShopProduct.boosterPack));
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(settle);
      await tester.pump();
    }
    expect(store.savedInventory.receivedOf(PurchaseSources.packs), 1);
    expect(store.savedInventory.coins, 350);
    expect(
      find.descendant(of: wallet, matching: find.text('350')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('only what Play delivered and was not received yet is due', () {
    const economy = EconomyConfig();
    const premium = Premium(packsBought: 3, premiumCoinGifts: 1);
    final change = ShopRewards.due(
      premium,
      const Inventory(received: {'booster_pack': 2, 'premium_coins': 1}),
      economy,
    );
    expect(change.coins, 300);
    expect(change.boosters[BoosterKind.crane], 3);
    expect(change.received, {'booster_pack': 3});
    expect(
      ShopRewards.due(
        premium,
        const Inventory(received: {'booster_pack': 3, 'premium_coins': 1}),
        economy,
      ).isEmpty,
      isTrue,
    );
  });

  test('a pack added and noted in one save: a replay adds nothing', () async {
    final store = MemoryGameStore(savedPremium: const Premium(packsBought: 1));
    final services = await _services(store);
    expect(await ShopRewards.claim(services), 300);
    // The app restarts: a new wallet reads the same save.
    final again = AppServices(store: store, shop: services.shop);
    expect(await ShopRewards.claim(again), 0);
    expect(store.savedInventory.coins, 300);
  });
}
