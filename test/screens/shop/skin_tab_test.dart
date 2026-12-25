import 'package:busloop/app_services.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/economy/passenger_skin.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/economy/shop_skin.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
import 'package:busloop/screens/shop/shop_tab.dart';
import 'package:busloop/screens/shop/widgets/skin_card_widget.dart';
import 'package:busloop/screens/shop/widgets/skin_stage_card_widget.dart';
import 'package:busloop/screens/shop/widgets/skin_stage_widget.dart';
import 'package:busloop/widgets/pixel_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 24, 9);
  late MemoryGameStore store;
  late AppServices services;

  setUp(() {
    store = MemoryGameStore(savedInventory: const Inventory(coins: 2000));
    services = AppServices(store: store);
  });

  Future<void> open(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = const Size(1080, 2400),
    ShopTab tab = ShopTab.buses,
    bool still = true,
  }) async {
    // The stage never settles while it moves.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: still);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ShopScreen(services: services, clock: () => now),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(ValueKey('shop-tab-${tab.name}')));
    await tester.pump();
  }

  Finder stageButton() => find.descendant(
    of: find.byType(SkinStageCardWidget),
    matching: find.byType(PixelButtonWidget),
  );

  PixelButtonWidget button(WidgetTester tester) =>
      tester.widget<PixelButtonWidget>(stageButton());

  ShopSkin onStage(WidgetTester tester) =>
      tester.widget<SkinStageWidget>(find.byType(SkinStageWidget)).skin;

  SkinCardWidget card(WidgetTester tester, String skin) =>
      tester.widget<SkinCardWidget>(find.byKey(ValueKey('skin-$skin')));

  Future<void> pick(WidgetTester tester, String skin) async {
    final finder = find.byKey(ValueKey('skin-$skin'));
    await tester.scrollUntilVisible(
      finder,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> press(WidgetTester tester) async {
    await tester.ensureVisible(stageButton());
    await tester.pumpAndSettle();
    await tester.tap(stageButton());
    await tester.pumpAndSettle();
  }

  testWidgets('the stage opens on the skin worn', (tester) async {
    await open(tester);
    expect(onStage(tester), BusSkin.city);
    expect(button(tester).label, 'In use');
    expect(button(tester).onPressed, isNull);
    expect(card(tester, 'city').worn, isTrue);
    expect(card(tester, 'rocket').price, 1500);
    expect(card(tester, 'raceCar').price, 2000);
  });

  testWidgets('a card tapped is tried on the stage, not bought', (
    tester,
  ) async {
    await open(tester);
    await pick(tester, 'raceCar');
    expect(onStage(tester), BusSkin.raceCar);
    expect(button(tester).label, '2000');
    expect(card(tester, 'raceCar').picked, isTrue);
    expect(card(tester, 'city').worn, isTrue);
    expect(store.savedInventory.coins, 2000);
    expect(store.savedSettings.busSkin, isNull);
  });

  testWidgets('a skin bought is paid in coins and worn at once', (
    tester,
  ) async {
    await open(tester);
    await pick(tester, 'rocket');
    await press(tester);
    expect(store.savedInventory.coins, 500);
    expect(store.savedInventory.receivedOf('bus_skin_rocket'), 1);
    expect(store.savedSettings.busSkin, 'rocket');
    expect(button(tester).label, 'In use');
    expect(card(tester, 'rocket').worn, isTrue);
    await pick(tester, 'city');
    expect(button(tester).label, 'Use');
    await press(tester);
    expect(store.savedSettings.busSkin, isNull);
    expect(card(tester, 'rocket').worn, isFalse);
    expect(card(tester, 'rocket').owned, isTrue);
    expect(store.savedInventory.coins, 500);
  });

  testWidgets('short of coins the shop says so', (tester) async {
    store.savedInventory = const Inventory(coins: 1000);
    await open(tester);
    await pick(tester, 'rocket');
    await press(tester);
    expect(store.savedInventory.coins, 1000);
    expect(find.text('Not enough coins.'), findsOneWidget);
    expect(store.savedSettings.busSkin, isNull);
  });

  testWidgets('a passenger skin is bought and worn on its own tab', (
    tester,
  ) async {
    await open(tester, tab: ShopTab.passengers);
    expect(onStage(tester), PassengerSkin.classic);
    await pick(tester, 'passenger-astronaut');
    await press(tester);
    expect(store.savedInventory.coins, 1200);
    expect(store.savedInventory.receivedOf('passenger_skin_astronaut'), 1);
    expect(store.savedSettings.passengerSkin, 'astronaut');
    expect(store.savedSettings.busSkin, isNull);
    expect(services.passengerSkin, PassengerSkin.astronaut);
    await pick(tester, 'passenger-classic');
    await press(tester);
    expect(store.savedSettings.passengerSkin, isNull);
    expect(services.passengerSkin, PassengerSkin.classic);
  });

  testWidgets('the stage moves, and stands still without animations', (
    tester,
  ) async {
    for (final still in [false, true]) {
      await open(tester, still: still);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.hasRunningAnimations, !still);
      await tester.pumpWidget(const SizedBox());
    }
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the skins fit on a small phone in $locale', (tester) async {
      const small = Size(720, 1280);
      await open(tester, locale: locale, size: small);
      await pick(tester, 'raceCar');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await open(tester, locale: locale, size: small, tab: ShopTab.passengers);
      await pick(tester, 'passenger-racer');
      expect(tester.takeException(), isNull);
    });
  }
}
