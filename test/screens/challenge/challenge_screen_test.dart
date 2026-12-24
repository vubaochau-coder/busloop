import 'package:busloop/app_services.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/daily_challenges.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/challenge/challenge_screen.dart';
import 'package:busloop/screens/challenge/cups_screen.dart';
import 'package:busloop/screens/challenge/widgets/challenge_day_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

int _bits(Iterable<int> days) =>
    days.fold(0, (bits, day) => bits | (1 << (day - 1)));

Future<void> _pump(WidgetTester tester, Set<int> solved) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final store = MemoryGameStore(
    savedProgress: const Progress(levelNumber: 12, levelsWon: 11),
    savedInventory: Inventory(
      received: {DailyChallenges.sourceOf(2026, 12): _bits(solved)},
    ),
  );
  final services = AppServices(
    store: store,
    clock: () => DateTime(2026, 12, 24, 17),
  );
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChallengeScreen(services: services),
    ),
  );
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
  await tester.pump();
}

ChallengeDayWidget _day(WidgetTester tester, int day) =>
    tester.widget(find.byKey(ValueKey('challenge-day-$day')));

void main() {
  testWidgets('stars on solved days, locks after today, today ringed', (
    tester,
  ) async {
    await _pump(tester, {1, 2, 3});
    expect(find.text('December 2026'), findsOneWidget);
    expect(_day(tester, 2).solved, isTrue);
    expect(_day(tester, 5).solved, isFalse);
    expect(_day(tester, 5).locked, isFalse);
    expect(_day(tester, 25).locked, isTrue);
    expect(_day(tester, 24).today, isTrue);
    expect(_day(tester, 24).glow, isNotNull);
    expect(_day(tester, 23).glow, isNull);
    expect(find.text('Play · Day 24'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    expect(find.text('3/31'), findsOneWidget);
  });

  testWidgets('today solved: the ring goes back to the last missed day', (
    tester,
  ) async {
    await _pump(tester, {24, 22});
    expect(_day(tester, 23).glow, isNotNull);
    expect(find.text('Play · Day 23'), findsOneWidget);
  });

  testWidgets('every day solved: a grey "Challenge complete"', (tester) async {
    await _pump(tester, {for (var d = 1; d <= 24; d++) d});
    expect(find.text('Challenge complete'), findsOneWidget);
    expect(find.textContaining('Play ·'), findsNothing);
  });

  testWidgets('the cup button opens the collection', (tester) async {
    await _pump(tester, {1});
    await tester.tap(find.byKey(const ValueKey('challenge-cups')));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    expect(find.byType(CupsScreen), findsOneWidget);
    expect(find.text('Cup collection'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);
  });
}
