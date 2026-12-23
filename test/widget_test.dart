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
  testWidgets('home opens level 1, its bar showing no passenger count', (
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
    expect(find.textContaining('Khách còn'), findsNothing);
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
    await pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await pumpHome(tester);
    await tester.tap(find.text('Tiếng Việt'));
    await pumpHome(tester);
    expect(find.text('Nhạc nền'), findsOneWidget);
    expect(services.settings.state.language, 'vi');
    await tester.tap(find.byKey(const ValueKey('settings-sound-icon')));
    await tester.pump();
    expect(services.settings.state.sound, isFalse);
    await tester.tap(find.byKey(const ValueKey('settings-music-icon')));
    await tester.pump();
    expect(services.settings.state.music, isFalse);
    await tester.tap(find.byKey(const ValueKey('settings-music-icon')));
    await tester.pump();
    expect(services.settings.state.musicLevel, 60);
  });

  testWidgets('the scenery picked in the settings is kept', (tester) async {
    final services = AppServices(store: MemoryGameStore());
    await tester.pumpWidget(BusLoopApp(services: services));
    await pumpUntil(tester, find.text('Play · Level 1'));
    await tester.tap(find.text('Settings'));
    await pumpHome(tester);
    expect(find.text('Auto'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-scenery')));
    await pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('scenery-time-night')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('scenery-weather-snow')));
    await tester.pump();
    expect(services.settings.state.scenePhase, 'night');
    expect(services.settings.state.sceneWeather, 'snow');
    await tester.tap(find.byKey(const ValueKey('scenery-done')));
    await pumpHome(tester);
    expect(find.text('Night · Snow'), findsOneWidget);
    expect(await services.store.settings(), services.settings.state);
  });

  testWidgets('the settings open from the play screen too', (tester) async {
    final services = AppServices(store: MemoryGameStore());
    await tester.pumpWidget(
      BusLoopApp(services: services, locale: const Locale('vi')),
    );
    await pumpUntil(tester, find.text('Chơi · Màn 1'));
    await tester.runAsync(() => tester.tap(find.text('Chơi · Màn 1')));
    await pumpUntil(tester, find.byTooltip('Cài đặt'));
    await tester.tap(find.byTooltip('Cài đặt'));
    await pumpHome(tester);
    expect(find.text('Hiệu ứng âm thanh'), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('settings-music-slider')),
      const Offset(-600, 0),
    );
    await tester.pump();
    expect(services.settings.state.musicLevel, 0);
    expect(services.settings.state.music, isFalse);
    await tester.tap(find.text('Xong'));
    await pumpHome(tester);
    expect(find.text('Nhạc nền'), findsNothing);
  });
}
