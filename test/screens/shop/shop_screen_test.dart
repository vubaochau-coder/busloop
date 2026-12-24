import 'dart:async';

import 'package:busloop/app_services.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/premium.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/data/weekly_deals.dart';
import 'package:busloop/economy/coin_shop.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/main.dart';
import 'package:busloop/premium/purchase_gateway.dart';
import 'package:busloop/premium/purchase_outcome.dart';
import 'package:busloop/premium/shop_cubit.dart';
import 'package:busloop/premium/shop_offer_status.dart';
import 'package:busloop/premium/shop_product.dart';
import 'package:busloop/premium/shop_state.dart';
import 'package:busloop/premium/store_purchase.dart';
import 'package:busloop/screens/home/home_screen.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
import 'package:busloop/widgets/pixel_button_widget.dart';
import 'package:busloop/widgets/pixel_icon.dart';
import 'package:busloop/widgets/pixel_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../widget_test.dart' show pumpHome, pumpUntil;

/// A store with [prices] by product id, delivering every purchase.
class _Gateway implements PurchaseGateway {
  _Gateway({this.available = true, this.prices = const {}});

  final bool available;
  final Map<String, String> prices;
  final bought = <String>[];
  final _purchased = StreamController<StorePurchase>.broadcast();

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<String?> priceOf(String productId) async => prices[productId];

  @override
  Future<List<StorePurchase>?> ownedPurchases() async => null;

  @override
  Future<PurchaseOutcome> buy(String productId, {bool consumable = false}) {
    bought.add(productId);
    _purchased.add(
      StorePurchase(productId: productId, token: 't${bought.length}'),
    );
    return Future.value(PurchaseOutcome.purchased);
  }

  @override
  Stream<StorePurchase> get purchased => _purchased.stream;

  @override
  Future<void> finish(
    StorePurchase purchase, {
    required bool consumable,
  }) async {}

  @override
  void dispose() {}
}

const _allPrices = {'remove_ads': '49.000 ₫', 'booster_pack': '25.000 ₫'};

Future<ShopCubit> _shop(_Gateway gateway, {Premium? premium}) async {
  final store = MemoryGameStore(savedPremium: premium ?? const Premium());
  final shop = ShopCubit(store: store, gateway: gateway);
  await shop.initialize();
  return shop;
}

Future<void> _pumpShop(WidgetTester tester, ShopCubit? shop) async {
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
      home: ShopScreen(
        services: AppServices(store: MemoryGameStore(), shop: shop),
      ),
    ),
  );
  await tester.pump();
}

PixelButtonWidget _button(WidgetTester tester, ShopProduct product) =>
    tester.widget(
      find.descendant(
        of: find.byKey(ValueKey('shop-${product.id}')),
        matching: find.byType(PixelButtonWidget),
      ),
    );

void main() {
  group('offer status', () {
    const premium = ShopProduct.premium;
    const pack = ShopProduct.boosterPack;
    final priced = ShopState(available: true, prices: _allPrices);

    test('a product with a price is for sale, then busy while buying', () {
      expect(priced.statusOf(pack), ShopOfferStatus.forSale);
      expect(
        priced.copyWith(busy: true).statusOf(pack),
        ShopOfferStatus.buying,
      );
    });

    test('a product the store has no price for is not on sale', () {
      const state = ShopState(available: true);
      expect(state.statusOf(pack), ShopOfferStatus.notOnSale);
    });

    test('no store on the device, still checking, owned', () {
      expect(const ShopState().statusOf(pack), ShopOfferStatus.unavailable);
      expect(
        const ShopState(checking: true).statusOf(pack),
        ShopOfferStatus.checking,
      );
      expect(
        priced.copyWith(checking: true).statusOf(pack),
        ShopOfferStatus.forSale,
      );
      final owner = priced.copyWith(premium: const Premium(adsRemoved: true));
      expect(owner.statusOf(premium), ShopOfferStatus.owned);
      expect(owner.statusOf(pack), ShopOfferStatus.forSale);
    });
  });

  testWidgets('every product shows its price and can be bought', (
    tester,
  ) async {
    final gateway = _Gateway(prices: _allPrices);
    final shop = await tester.runAsync(() => _shop(gateway));
    await _pumpShop(tester, shop);
    expect(find.text('49.000 ₫'), findsOneWidget);
    expect(find.text('25.000 ₫'), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);
    await tester.tap(find.text('25.000 ₫'));
    await tester.pump();
    expect(gateway.bought, [ShopProduct.boosterPack.id]);
  });

  testWidgets('products without a price say they are coming soon', (
    tester,
  ) async {
    final shop = await tester.runAsync(() => _shop(_Gateway()));
    await _pumpShop(tester, shop);
    expect(find.text('Coming soon'), findsNWidgets(2));
    expect(
      find.text("Some items aren't on sale yet. Check back later!"),
      findsOne,
    );
    for (final product in ShopProduct.values) {
      expect(_button(tester, product).onPressed, isNull);
    }
  });

  testWidgets('without a store the shop says so', (tester) async {
    final shop = await tester.runAsync(
      () => _shop(_Gateway(available: false, prices: _allPrices)),
    );
    await _pumpShop(tester, shop);
    expect(find.text("The shop isn't available on this device."), findsOne);
    expect(find.text('Coming soon'), findsNWidgets(2));
  });

  testWidgets('Premium already bought shows as owned', (tester) async {
    final shop = await tester.runAsync(
      () => _shop(
        _Gateway(prices: _allPrices),
        premium: const Premium(adsRemoved: true),
      ),
    );
    await _pumpShop(tester, shop);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Owned'), findsNothing, reason: 'no button at the end');
    expect(find.text('49.000 ₫'), findsNothing);
    expect(find.text('Buy once, keep it forever.'), findsNothing);
  });

  testWidgets('the home screen opens the shop and its back arrow returns', (
    tester,
  ) async {
    final store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 1),
    );
    await tester.pumpWidget(
      BusLoopApp(
        services: AppServices(store: store),
        locale: const Locale('en'),
      ),
    );
    await pumpUntil(tester, find.byType(HomeScreen));
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is PixelIconWidget && w.icon == PixelIcon.shop,
      ),
    );
    await pumpHome(tester);
    expect(find.byType(ShopScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shop-back')));
    await pumpHome(tester);
    expect(find.byType(ShopScreen), findsNothing);
  });

  group('the red dot on the home shop button', () {
    Future<void> home(WidgetTester tester, MemoryGameStore store) async {
      await tester.pumpWidget(
        BusLoopApp(
          services: AppServices(store: store),
          locale: const Locale('en'),
        ),
      );
      await pumpUntil(tester, find.byType(HomeScreen));
      await pumpHome(tester);
    }

    final badge = find.byKey(const ValueKey('home-shop-badge'));

    testWidgets('shows while a weekly deal is open, once Crane unlocks', (
      tester,
    ) async {
      final store = MemoryGameStore(
        savedProgress: const Progress(levelNumber: 3, levelsWon: 2),
      );
      await home(tester, store);
      expect(badge, findsOneWidget);
    });

    testWidgets('hides before Crane unlocks', (tester) async {
      final store = MemoryGameStore(
        savedProgress: const Progress(levelNumber: 2, levelsWon: 1),
      );
      await home(tester, store);
      expect(badge, findsNothing);
    });

    testWidgets('hides once the weekly pack is bought', (tester) async {
      final week = CoinShop.weekOf(DailyRewards.dayOf(DateTime.now()));
      final store = MemoryGameStore(
        savedProgress: const Progress(levelNumber: 3, levelsWon: 2),
        savedWeeklyDeals: WeeklyDeals(boughtWeek: week),
      );
      await home(tester, store);
      expect(badge, findsNothing);
    });
  });
}
