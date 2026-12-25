import 'package:busloop/app_services.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/economy/passenger_skin.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/shop/shop_screen.dart';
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
  }) async {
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
    await tester.pumpAndSettle();
  }

  Finder buttonOf(String skin) => find.descendant(
    of: find.byKey(ValueKey('skin-$skin')),
    matching: find.byType(PixelButtonWidget),
  );

  PixelButtonWidget button(WidgetTester tester, String skin) =>
      tester.widget<PixelButtonWidget>(buttonOf(skin));

  Future<void> tapSkin(WidgetTester tester, String skin) async {
    await tester.scrollUntilVisible(buttonOf(skin), 200);
    await tester.ensureVisible(buttonOf(skin));
    await tester.pumpAndSettle();
    await tester.tap(buttonOf(skin));
    await tester.pumpAndSettle();
  }

  testWidgets('the city skin is worn until another is bought', (tester) async {
    await open(tester);
    await tester.scrollUntilVisible(buttonOf('raceCar'), 200);
    expect(find.text('Bus skins'), findsOneWidget);
    expect(button(tester, 'city').label, 'In use');
    expect(button(tester, 'city').onPressed, isNull);
    Finder price(String skin, String coins) =>
        find.descendant(of: buttonOf(skin), matching: find.text(coins));
    expect(price('rocket', '1500'), findsOneWidget);
    expect(price('raceCar', '2000'), findsOneWidget);
  });

  testWidgets('a skin bought is paid in coins and worn at once', (
    tester,
  ) async {
    await open(tester);
    await tapSkin(tester, 'rocket');
    expect(store.savedInventory.coins, 500);
    expect(store.savedInventory.receivedOf('bus_skin_rocket'), 1);
    expect(store.savedSettings.busSkin, 'rocket');
    expect(button(tester, 'rocket').label, 'In use');
    expect(button(tester, 'city').label, 'Use');
    await tapSkin(tester, 'city');
    expect(store.savedSettings.busSkin, isNull);
    expect(button(tester, 'rocket').label, 'Use');
    expect(store.savedInventory.coins, 500);
  });

  testWidgets('short of coins the shop says so', (tester) async {
    store.savedInventory = const Inventory(coins: 1000);
    await open(tester);
    await tapSkin(tester, 'rocket');
    expect(store.savedInventory.coins, 1000);
    expect(find.text('Not enough coins.'), findsOneWidget);
    expect(store.savedSettings.busSkin, isNull);
  });

  testWidgets('a passenger skin is bought and worn on its own shelf', (
    tester,
  ) async {
    await open(tester);
    await tester.scrollUntilVisible(buttonOf('passenger-racer'), 200);
    expect(find.text('Passenger skins'), findsOneWidget);
    expect(button(tester, 'passenger-classic').label, 'In use');
    await tapSkin(tester, 'passenger-astronaut');
    expect(store.savedInventory.coins, 1200);
    expect(store.savedInventory.receivedOf('passenger_skin_astronaut'), 1);
    expect(store.savedSettings.passengerSkin, 'astronaut');
    expect(store.savedSettings.busSkin, isNull);
    expect(button(tester, 'passenger-astronaut').label, 'In use');
    expect(button(tester, 'passenger-classic').label, 'Use');
    expect(button(tester, 'city').label, 'In use');
    expect(services.passengerSkin, PassengerSkin.astronaut);
    await tapSkin(tester, 'passenger-classic');
    expect(store.savedSettings.passengerSkin, isNull);
    expect(services.passengerSkin, PassengerSkin.classic);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the skins fit on a small phone in $locale', (tester) async {
      await open(tester, locale: locale, size: const Size(720, 1280));
      await tester.scrollUntilVisible(buttonOf('passenger-racer'), 200);
      expect(tester.takeException(), isNull);
    });
  }
}
