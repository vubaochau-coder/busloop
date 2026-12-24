import 'package:busloop/app_services.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/weekly_deals.dart';
import 'package:busloop/economy/coin_shop.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
import 'package:busloop/widgets/pixel_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // A Thursday.
  final now = DateTime(2026, 12, 24, 9);
  late MemoryGameStore store;

  setUp(() {
    store = MemoryGameStore(savedInventory: const Inventory(coins: 300));
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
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
  }

  Finder buttonOf(String tile) => find.descendant(
    of: find.byKey(ValueKey(tile)),
    matching: find.byType(PixelButtonWidget),
  );

  Future<void> tapTile(WidgetTester tester, String tile) async {
    await tester.scrollUntilVisible(buttonOf(tile), 200);
    await tester.ensureVisible(buttonOf(tile));
    await tester.pumpAndSettle();
    await tester.tap(buttonOf(tile));
    await tester.pumpAndSettle();
  }

  testWidgets('every offer shows its price in coins', (tester) async {
    await open(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('coin-offer-weekly')),
      200,
    );
    expect(find.text('Spend coins'), findsOneWidget);
    expect(find.text('100'), findsNWidgets(2));
    expect(find.text('270'), findsNWidgets(2));
    expect(find.text('50'), findsNWidgets(2));
    expect(find.text('-10%'), findsOneWidget);
    expect(find.text('-50%'), findsOneWidget);
  });

  testWidgets('buying a combo spends the coins and adds the boosters', (
    tester,
  ) async {
    await open(tester);
    await tapTile(tester, 'coin-combo-crane');
    expect(store.savedInventory.coins, 30);
    expect(store.savedInventory.countOf(BoosterKind.crane), 3);
    expect(find.text('+3 Crane'), findsOneWidget);
  });

  testWidgets('short of coins the shop says so', (tester) async {
    store.savedInventory = const Inventory(coins: 40);
    await open(tester);
    await tapTile(tester, 'coin-weekly-recolor');
    expect(store.savedInventory.coins, 40);
    expect(find.text('Not enough coins.'), findsOneWidget);
  });

  testWidgets('a weekly deal bought shows the days left', (tester) async {
    await open(tester);
    await tapTile(tester, 'coin-weekly-crane');
    expect(store.savedInventory.countOf(BoosterKind.crane), 1);
    final button = tester.widget<PixelButtonWidget>(
      buttonOf('coin-weekly-crane'),
    );
    expect(button.onPressed, isNull);
    expect(button.label, '4 days left');
    final other = tester.widget<PixelButtonWidget>(
      buttonOf('coin-weekly-recolor'),
    );
    expect(other.onPressed, isNotNull);
  });

  testWidgets('a weekly deal bought ahead of time waits for it', (
    tester,
  ) async {
    store.savedWeeklyDeals = WeeklyDeals(
      boughtWeek: {
        BoosterKind.recolor: CoinShop.weekOf(DailyRewards.dayOf(now)) + 2,
      },
    );
    await open(tester);
    await tester.scrollUntilVisible(buttonOf('coin-weekly-recolor'), 200);
    expect(find.text('18 days left'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the coin shop fits on a small phone in $locale', (
      tester,
    ) async {
      store.savedWeeklyDeals = WeeklyDeals(
        boughtWeek: {
          BoosterKind.crane: CoinShop.weekOf(DailyRewards.dayOf(now)),
        },
      );
      tester.view.physicalSize = const Size(720, 1280);
      tester.view.devicePixelRatio = 2;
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
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('coin-offer-weekly')),
        200,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
