import 'package:busloop/app_services.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps real frames until [finder] shows (levels load off the UI thread);
/// a last frame a second later ends route transitions.
Future<void> pumpUntil(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 50 && finder.evaluate().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await tester.pump();
    }
  });
  await tester.pump(const Duration(seconds: 1));
}

/// Ends a route transition back to the home screen, whose picture moves
/// all the time, so `pumpAndSettle` would never settle there.
Future<void> pumpHome(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('home opens level 1 with every passenger waiting', (
    tester,
  ) async {
    await tester.pumpWidget(
      BusLoopApp(
        services: AppServices(store: MemoryGameStore()),
        locale: const Locale('vi'),
      ),
    );
    await pumpUntil(tester, find.text('Chơi · Màn 1'));
    // The level loads with real file reads: start it outside the fake clock.
    await tester.runAsync(() => tester.tap(find.text('Chơi · Màn 1')));
    await pumpUntil(tester, find.text("Màn 1", skipOffstage: false));
    expect(find.text('Màn 1'), findsOneWidget);
    final left = find.textContaining('Khách còn ');
    expect(left, findsOneWidget);
    final text = (left.evaluate().single.widget as Text).data!;
    final [shown, total] = text.substring('Khách còn '.length).split(' / ');
    expect(shown, total);
    expect(int.parse(total), greaterThanOrEqualTo(7 * 4));
    expect(find.text('Màn 3'), findsOneWidget, reason: 'locked booster');
    await tester.tap(find.byTooltip('Trang chủ'));
    await pumpHome(tester);
    expect(find.text('Chơi · Màn 1'), findsOneWidget);
  });

  testWidgets('the language picked in the settings changes the app', (
    tester,
  ) async {
    final services = AppServices(store: MemoryGameStore());
    await tester.pumpWidget(BusLoopApp(services: services));
    await pumpUntil(tester, find.text('Play · Level 1'));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiếng Việt'));
    await tester.pumpAndSettle();
    expect(find.text('Cài đặt'), findsOneWidget);
    expect(services.settings.state.language, 'vi');
    await tester.tap(find.byKey(const ValueKey('settings-sound')));
    await tester.pumpAndSettle();
    expect(services.settings.state.sound, isFalse);
  });
}
