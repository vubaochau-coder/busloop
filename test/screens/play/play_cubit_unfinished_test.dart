import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/challenge_day.dart';
import 'package:busloop/economy/daily_challenges.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/economy/wallet.dart';
import 'package:busloop/engine/rules/board.dart';
import 'package:busloop/screens/play/play_cubit.dart';
import 'package:busloop/screens/play/play_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../engine/lot_test_helpers.dart';
import 'play_cubit_test.dart' show FakeAds;

/// Levels left before their end (roadmap 3.3).
void main() {
  late MemoryGameStore store;
  final level = sampleLevel();

  setUp(() {
    store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 12, levelsWon: 11),
    );
  });

  Future<PlayCubit> open({ChallengeDay? challenge}) async {
    final wallet = Wallet(store);
    final cubit = PlayCubit(
      store: store,
      wallet: wallet,
      ads: FakeAds(),
      challenges: DailyChallenges(
        store: store,
        wallet: wallet,
        economy: const EconomyConfig(),
        clock: () => DateTime(2026, 12, 24, 17),
      ),
      challenge: challenge,
    );
    await cubit.load();
    return cubit;
  }

  Board moved() => Board.fromLevel(level)..tapBus(1);

  test('a level left goes on, its ad revive still used', () async {
    final cubit = await open();
    expect(cubit.takeUnfinished(), isNull);
    cubit.jammed();
    await cubit.reviveWithAd();
    await cubit.keep(level, moved(), 1, 42);
    final again = await open();
    expect(again.state.adReviveUsed, isTrue);
    expect(again.state.phase, PlayPhase.playing);
    final left = again.takeUnfinished()!;
    expect(left.levelNumber, 12);
    expect(left.board.moves, 1);
    expect((left.taps, left.seconds), (1, 42));
    expect(again.takeUnfinished(), isNull, reason: 'only once');
  });

  test('a jam seen before leaving is not counted again', () async {
    final cubit = await open();
    expect(cubit.jammed(), isTrue);
    await cubit.keep(level, moved(), 1, 1);
    final again = await open();
    expect(again.jammed(), isFalse);
    expect(again.state.phase, PlayPhase.jammed);
    expect(store.savedProgress.jams, 1);
    await again.reviveWithAd();
    await again.keep(level, moved(), 1, 1);
    expect(again.jammed(), isTrue, reason: 'a new jam');
    expect(store.savedProgress.jams, 2);
  });

  test('a win or a restart forgets the level', () async {
    final cubit = await open();
    await cubit.keep(level, moved(), 1, 1);
    cubit.restart();
    expect(store.savedUnfinished, isEmpty);
    await cubit.keep(level, moved(), 1, 1);
    await cubit.won();
    expect(store.savedUnfinished, isEmpty);
    await cubit.keep(level, moved(), 1, 1);
    expect(store.savedUnfinished, isEmpty, reason: 'already won');
  });

  test('the main run and each challenge day are left apart', () async {
    const yesterday = ChallengeDay(year: 2026, month: 12, day: 23);
    const today = ChallengeDay(year: 2026, month: 12, day: 24);
    for (final day in [null, yesterday, today]) {
      await (await open(challenge: day)).keep(level, moved(), 1, 1);
    }
    expect(store.savedUnfinished.keys, [
      12,
      yesterday.levelNumber,
      today.levelNumber,
    ]);
    final cubit = await open(challenge: today);
    expect(cubit.takeUnfinished()!.levelNumber, today.levelNumber);
    await cubit.won();
    expect((await open()).takeUnfinished()!.levelNumber, 12);
    final late = await open(challenge: yesterday);
    expect(late.takeUnfinished()!.levelNumber, yesterday.levelNumber);
  });

  test('levels that can no longer be played are dropped', () async {
    const old = ChallengeDay(year: 2026, month: 11, day: 30);
    await (await open(challenge: old)).keep(level, moved(), 1, 1);
    await (await open()).keep(level, moved(), 1, 1);
    await open(challenge: const ChallengeDay(year: 2026, month: 12, day: 1));
    expect(store.savedUnfinished.keys, [12]);
    store.savedProgress = const Progress(levelNumber: 13, levelsWon: 12);
    expect((await open()).takeUnfinished(), isNull);
    expect(store.savedUnfinished, isEmpty);
  });
}
