import 'package:busloop/app_services.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/data/unfinished_level.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/game/lot_game.dart';
import 'package:busloop/l10n/app_localizations.dart';
import 'package:busloop/screens/play/play_screen.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../engine/lot_test_helpers.dart';
import '../../widget_test.dart' show pumpHome, pumpUntil;

/// The play again button of the top bar (roadmap 5).
void main() {
  setUp(rootBundle.clear);

  final button = find.byKey(const ValueKey('hud-restart'));

  testWidgets('asks first, then starts the level over; grey when untouched', (
    tester,
  ) async {
    final level = sampleLevel();
    final store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 2, levelsWon: 1),
    );
    await store.saveUnfinishedLevel(
      UnfinishedLevel(
        levelNumber: 2,
        level: level,
        board: Board.fromLevel(level)..tapBus(1),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: PlayScreen(services: AppServices(store: store)),
      ),
    );
    final view = find.byType(GameWidget<LotGame>);
    await pumpUntil(tester, view);
    final game = tester.widget<GameWidget<LotGame>>(view).game!;

    await tester.tap(button);
    await pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('restart-cancel')));
    await pumpHome(tester);
    expect(game.board.moves, 1);
    expect(store.savedUnfinished, isNotEmpty);

    await tester.tap(button);
    await pumpHome(tester);
    await tester.tap(find.byKey(const ValueKey('restart-confirm')));
    await pumpHome(tester);
    expect(game.board.touched, isFalse);
    expect(store.savedUnfinished, isEmpty);

    await tester.tap(button, warnIfMissed: false);
    await pumpHome(tester);
    expect(find.byKey(const ValueKey('restart-confirm')), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
