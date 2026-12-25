import 'package:busloop/app_services.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/weekly_deals.dart';
import 'package:busloop/economy/coin_shop.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/premium/shop_product.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
import 'package:busloop/screens/shop/shop_tab.dart';
import 'package:busloop/screens/shop/widgets/shop_wallet_widget.dart';
import 'package:busloop/widgets/pixel_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A Thursday.
  final now = DateTime(2026, 12, 24, 9);
  final thisWeek = CoinShop.weekOf(DailyRewards.dayOf(now));
  late MemoryGameStore store;

  setUp(() {
    store = MemoryGameStore(savedInventory: const Inventory(coins: 300));
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(1080, 2400),
    ShopTab tab = ShopTab.boosters,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ShopScreen(
          services: AppServices(store: store),
          clock: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('shop-tab-${tab.name}')));
    await tester.pumpAndSettle();
  }

  Finder buttonOf(String item) => find.descendant(
    of: find.byKey(ValueKey('coin-$item')),
    matching: find.byType(PixelButtonWidget),
  );

  Future<void> tapItem(WidgetTester tester, String item) async {
    await tester.scrollUntilVisible(buttonOf(item), 200);
    await tester.ensureVisible(buttonOf(item));
    await tester.pumpAndSettle();
    await tester.tap(buttonOf(item));
    await tester.pumpAndSettle();
  }

  int wallet(WidgetTester tester) =>
      tester.widget<ShopWalletWidget>(find.byType(ShopWalletWidget)).coins;

  testWidgets('each item is a row named after what is inside', (tester) async {
    await open(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('coin-recolorCombo')),
      200,
    );
    expect(find.text('Weekly deal'), findsNothing);
    expect(find.text('x1 Crane'), findsOneWidget);
    expect(find.text('x1 Recolor'), findsOneWidget);
    expect(find.text('Combo x3 Crane'), findsOneWidget);
    expect(find.text('Combo x3 Recolor'), findsOneWidget);
    expect(find.text('-10%'), findsNWidgets(2));
    expect(wallet(tester), 300);
  });

  testWidgets('the weekly pack closes the deals, under the booster pack', (
    tester,
  ) async {
    await open(tester, tab: ShopTab.deals);
    await tester.scrollUntilVisible(buttonOf('weeklyPack'), 200);
    expect(find.text('Weekly deal'), findsOneWidget);
    expect(find.text('x1 Crane + x1 Recolor'), findsOneWidget);
    expect(find.text('-50%'), findsOneWidget);
    expect(find.text('Combo x3 Crane'), findsNothing);
    final weekly = tester.getTopLeft(buttonOf('weeklyPack')).dy;
    final pack = tester
        .getTopLeft(find.byKey(ValueKey('shop-${ShopProduct.boosterPack.id}')))
        .dy;
    expect(weekly, greaterThan(pack));
  });

  testWidgets('the deals tab has a red dot until the weekly pack is bought', (
    tester,
  ) async {
    final dot = find.byKey(const ValueKey('shop-deals-badge'));
    await open(tester);
    expect(dot, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('shop-tab-deals')));
    await tester.pumpAndSettle();
    await tapItem(tester, 'weeklyPack');
    expect(dot, findsNothing);
  });

  testWidgets('buying a combo spends the coins and adds the boosters', (
    tester,
  ) async {
    await open(tester);
    await tapItem(tester, 'craneCombo');
    expect(store.savedInventory.coins, 30);
    expect(store.savedInventory.countOf(BoosterKind.crane), 3);
    expect(find.text('+3 Crane'), findsOneWidget);
    expect(wallet(tester), 30);
  });

  testWidgets('short of coins the shop says so', (tester) async {
    store.savedInventory = const Inventory(coins: 40);
    await open(tester);
    await tapItem(tester, 'crane');
    expect(store.savedInventory.coins, 40);
    expect(find.text('Not enough coins.'), findsOneWidget);
  });

  testWidgets('the weekly pack, once bought, says owned', (tester) async {
    await open(tester, tab: ShopTab.deals);
    await tapItem(tester, 'weeklyPack');
    expect(store.savedInventory.coins, 200);
    expect(store.savedInventory.countOf(BoosterKind.recolor), 1);
    final button = tester.widget<PixelButtonWidget>(buttonOf('weeklyPack'));
    expect(button.onPressed, isNull);
    expect(button.label, 'Owned');
  });

  testWidgets('a pack bought ahead of time stays owned', (tester) async {
    store.savedWeeklyDeals = WeeklyDeals(boughtWeek: thisWeek + 2);
    await open(tester, tab: ShopTab.deals);
    await tester.scrollUntilVisible(buttonOf('weeklyPack'), 200);
    final button = tester.widget<PixelButtonWidget>(buttonOf('weeklyPack'));
    expect(button.onPressed, isNull);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the coin shop fits on a small phone in $locale', (
      tester,
    ) async {
      store.savedWeeklyDeals = WeeklyDeals(boughtWeek: thisWeek);
      await open(tester, locale: locale, size: const Size(720, 1280));
      await tester.scrollUntilVisible(buttonOf('recolorCombo'), 200);
      await tester.tap(find.byKey(const ValueKey('shop-tab-deals')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(buttonOf('weeklyPack'), 200);
      expect(tester.takeException(), isNull);
    });
  }
}
