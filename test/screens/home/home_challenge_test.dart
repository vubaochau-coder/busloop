import 'package:busloop/app_services.dart';
import 'package:busloop/data/daily_reward.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/main.dart';
import 'package:busloop/screens/challenge/challenge_screen.dart';
import 'package:busloop/screens/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../widget_test.dart' show pumpHome, pumpUntil;

Future<void> _home(WidgetTester tester, int levelNumber) async {
  final store = MemoryGameStore(
    savedProgress: Progress(
      levelNumber: levelNumber,
      levelsWon: levelNumber - 1,
    ),
    // Today's daily reward is claimed: no sheet over the home screen.
    savedDailyReward: DailyReward(
      lastDay: DailyRewards.dayOf(DateTime.now()),
      claims: 1,
    ),
  );
  await tester.pumpWidget(
    BusLoopApp(
      services: AppServices(store: store),
      locale: const Locale('en'),
    ),
  );
  await pumpUntil(tester, find.byType(HomeScreen));
  await pumpHome(tester);
}

void main() {
  final button = find.byKey(const ValueKey('home-challenge'));
  final dot = find.byKey(const ValueKey('home-challenge-dot'));

  testWidgets('before level 10 the calendar is grey and locked', (
    tester,
  ) async {
    await _home(tester, 9);
    expect(button, findsOneWidget);
    expect(find.byKey(const ValueKey('home-challenge-lock')), findsOneWidget);
    expect(dot, findsNothing);
    await tester.tap(button);
    await pumpHome(tester);
    expect(find.byType(ChallengeScreen), findsNothing);
    expect(find.text('Daily challenge opens at level 10'), findsOneWidget);
  });

  testWidgets('from level 10 a calendar button with a dot opens it', (
    tester,
  ) async {
    await _home(tester, 10);
    expect(button, findsOneWidget);
    expect(dot, findsOneWidget);
    expect(find.byKey(const ValueKey('home-challenge-lock')), findsNothing);
    await tester.tap(button);
    await pumpHome(tester);
    expect(find.byType(ChallengeScreen), findsOneWidget);
  });
}
