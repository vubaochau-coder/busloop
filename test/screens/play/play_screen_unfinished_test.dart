import 'dart:convert';

import 'package:busloop/app_services.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/data/unfinished_level.dart';
import 'package:busloop/economy/challenge_day.dart';
import 'package:busloop/engine/level/board_codec.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/game/lot_game.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/play/play_screen.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../engine/lot_test_helpers.dart';
import '../../widget_test.dart' show pumpUntil;

final _game = find.byType(GameWidget<LotGame>);

/// Opens the play screen of a freshly started app over [store].
Future<LotGame> _open(
  WidgetTester tester,
  MemoryGameStore store,
  ChallengeDay? challenge,
) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PlayScreen(
        services: AppServices(store: store),
        challenge: challenge,
      ),
    ),
  );
  await pumpUntil(tester, _game);
  return tester.widget<GameWidget<LotGame>>(_game).game!;
}

String _board(LotGame game) => jsonEncode(BoardCodec.toJson(game.board));

/// Taps a bus and closes the app at once, its bus still driving; then
/// opens it again.
Future<void> _leaveAndReturn(
  WidgetTester tester,
  MemoryGameStore store, [
  ChallengeDay? day,
]) async {
  final game = await _open(tester, store, day);
  final fresh = _board(game);
  final taps = game.taps;
  final bus = game.board.lot.tappableBuses.first;
  game.tapAt(game.scene.planner.lotPose(bus).center);
  final left = _board(game);
  expect(left, isNot(fresh));
  await tester.pumpWidget(const SizedBox());
  final again = await _open(tester, store, day);
  expect(identical(again, game), isFalse);
  expect(_board(again), left);
  expect(again.taps, taps + 1);
  await tester.pumpWidget(const SizedBox());
}

void main() {
  // A bundle read under the fake clock of one test never ends in the next.
  setUp(rootBundle.clear);

  testWidgets('a level left goes on where it was', (tester) async {
    final store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 2, levelsWon: 1),
    );
    await _leaveAndReturn(tester, store);
    expect(store.savedUnfinished.keys, [2]);
  });

  testWidgets('a daily challenge left goes on where it was', (tester) async {
    const day = ChallengeDay(year: 2026, month: 12, day: 24);
    final level = sampleLevel();
    final store = MemoryGameStore();
    // Left once already: searching the level of a day is slow in a test.
    await store.saveUnfinishedLevel(
      UnfinishedLevel(
        levelNumber: day.levelNumber,
        level: level,
        board: Board.fromLevel(level)..tapBus(1),
        taps: 1,
      ),
    );
    await _leaveAndReturn(tester, store, day);
    expect(store.savedUnfinished.keys, [day.levelNumber]);
  });
}
