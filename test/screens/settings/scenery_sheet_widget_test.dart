import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/game/ambience/day_phase.dart';
import 'package:busloop/game/ambience/weather.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/settings/widgets/scenery_sheet_widget.dart';
import 'package:busloop/screens/settings/widgets/scenery_tile_widget.dart';
import 'package:busloop/settings/settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SettingsCubit cubit;

  setUp(() => cubit = SettingsCubit(MemoryGameStore()));

  Future<void> pumpSheet(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: ScenerySheetWidget(cubit: cubit),
          ),
        ),
      ),
    );
  }

  SceneryTileWidget tile(WidgetTester tester, String key) =>
      tester.widget<SceneryTileWidget>(find.byKey(ValueKey(key)));

  testWidgets('each tile shows the scene its choice gives', (tester) async {
    await cubit.setScenePhase('night');
    await cubit.setSceneWeather('snow');
    await pumpSheet(tester);
    for (final (key, phase, weather) in [
      ('scenery-time-day', DayPhase.day, Weather.clear),
      ('scenery-time-dusk', DayPhase.dusk, Weather.clear),
      ('scenery-weather-snow', DayPhase.night, Weather.snow),
      ('scenery-weather-auto', DayPhase.night, null),
      ('scenery-weather-clear', DayPhase.night, Weather.clear),
    ]) {
      expect(tile(tester, key).ambience.phase, phase, reason: key);
      if (weather != null) {
        expect(tile(tester, key).ambience.weather, weather, reason: key);
      }
    }
    expect(tile(tester, 'scenery-time-night').selected, isTrue);
    expect(tile(tester, 'scenery-time-auto').selected, isFalse);
  });

  testWidgets('a tapped tile is picked and the others follow it', (
    tester,
  ) async {
    await pumpSheet(tester);
    expect(tile(tester, 'scenery-time-auto').selected, isTrue);
    await tester.tap(find.byKey(const ValueKey('scenery-time-dusk')));
    await tester.pump();
    expect(cubit.state.scenePhase, 'dusk');
    expect(tile(tester, 'scenery-time-dusk').selected, isTrue);
    expect(tile(tester, 'scenery-weather-snow').ambience.phase, DayPhase.dusk);
  });
}
