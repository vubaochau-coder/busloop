import 'package:busloop/app_services.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/premium.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/main.dart';
import 'package:busloop/premium/shop_cubit.dart';
import 'package:busloop/screens/home/home_screen.dart';
import 'package:busloop/screens/shop/shop_rewards.dart';
import 'package:busloop/screens/shop/premium_sheet_widget.dart';
import 'package:busloop/widgets/pixel_icon_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../premium/shop_cubit_test.dart' show FakeGateway;
import '../../widget_test.dart' show pumpHome, pumpUntil;

Future<AppServices> _services(MemoryGameStore store) async {
  final shop = ShopCubit(store: store, gateway: FakeGateway()..owned = null);
  await shop.initialize();
  return AppServices(store: store, shop: shop);
}

MemoryGameStore _store(Premium premium) => MemoryGameStore(
  savedProgress: const Progress(levelNumber: 1),
  savedPremium: premium,
);

Future<void> _home(WidgetTester tester, AppServices services) async {
  await tester.pumpWidget(
    BusLoopApp(services: services, locale: const Locale('en')),
  );
  await pumpUntil(tester, find.byType(HomeScreen));
  await pumpHome(tester);
}

void main() {
  final badge = find.byKey(const ValueKey('home-vip'));

  testWidgets('the VIP badge shows once Premium is bought and opens it', (
    tester,
  ) async {
    final store = _store(const Premium(adsRemoved: true));
    final services = (await tester.runAsync(() => _services(store)))!;
    await _home(tester, services);
    expect(badge, findsOneWidget);
    expect(
      find.descendant(of: badge, matching: find.text('VIP')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: badge, matching: find.byType(PixelIconWidget)),
      findsNothing,
      reason: 'no crown: the icon broke up at badge size',
    );
    await tester.tap(badge);
    await pumpHome(tester);
    final sheet = tester.widget<PremiumSheetWidget>(
      find.byType(PremiumSheetWidget),
    );
    expect(sheet.coins, 500);
  });

  testWidgets('no VIP badge without Premium', (tester) async {
    final services = (await tester.runAsync(
      () => _services(_store(const Premium())),
    ))!;
    await _home(tester, services);
    expect(badge, findsNothing);
  });

  testWidgets('the home screen adds the Premium coins once', (tester) async {
    final store = _store(const Premium(adsRemoved: true, premiumCoinGifts: 1));
    final services = (await tester.runAsync(() => _services(store)))!;
    await _home(tester, services);
    expect(store.savedInventory.coins, 500);
    expect(store.savedInventory.receivedOf('premium_coins'), 1);
    expect(await tester.runAsync(() => ShopRewards.claim(services)), 0);
    expect(store.savedInventory.coins, 500);
  });

  testWidgets('the home screen adds booster packs paid for', (tester) async {
    final store = _store(const Premium(packsBought: 1));
    final services = (await tester.runAsync(() => _services(store)))!;
    await _home(tester, services);
    expect(store.savedInventory.coins, 300);
    expect(store.savedInventory.receivedOf('booster_pack'), 1);
    expect(find.text('300'), findsWidgets, reason: 'the wallet shows them');
  });
}
