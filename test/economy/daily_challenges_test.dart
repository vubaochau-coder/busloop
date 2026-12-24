import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/challenge_cup.dart';
import 'package:busloop/economy/daily_challenges.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/economy/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryGameStore store;
  late DateTime now;
  late DailyChallenges challenges;

  setUp(() {
    store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 12, levelsWon: 11),
      savedInventory: const Inventory(coins: 5),
    );
    now = DateTime(2026, 12, 24, 17, 15);
    challenges = DailyChallenges(
      store: store,
      wallet: Wallet(store),
      economy: const EconomyConfig(),
      clock: () => now,
    );
  });

  test('opens from level 10', () async {
    expect(await challenges.isOpen(), isTrue);
    store.savedProgress = const Progress(levelNumber: 9, levelsWon: 8);
    expect(await challenges.isOpen(), isFalse);
    store.savedProgress = const Progress(levelNumber: 10, levelsWon: 9);
    expect(await challenges.isOpen(), isTrue);
  });

  test('a new month: nothing solved, today to play', () async {
    final month = await challenges.thisMonth();
    expect((month.year, month.month, month.today), (2026, 12, 24));
    expect(month.solved, isEmpty);
    expect(month.target, 24);
    expect(month.todayOpen, isTrue);
  });

  test('solving a day gives 20 coins once, with its star', () async {
    expect(await challenges.solve(24), 20);
    expect(store.savedInventory.coins, 25);
    expect(
      store.savedInventory.receivedOf(DailyChallenges.sourceOf(2026, 12)),
      1 << 23,
    );
    expect(await challenges.solve(24), 0, reason: 'no coins twice');
    expect(store.savedInventory.coins, 25);
    final month = await challenges.thisMonth();
    expect(month.solved, {24});
    expect(month.todayOpen, isFalse);
  });

  test(
    'after today, the last missed day before it, then the one before',
    () async {
      await challenges.solve(24);
      expect((await challenges.thisMonth()).target, 23);
      expect(await challenges.solve(23), 20, reason: 'a missed day pays too');
      expect((await challenges.thisMonth()).target, 22);
      expect(store.savedInventory.coins, 45);
    },
  );

  test('every day up to today solved: nothing to play', () async {
    for (var day = 1; day <= 24; day++) {
      await challenges.solve(day);
    }
    expect((await challenges.thisMonth()).target, isNull);
    expect(store.savedInventory.coins, 5 + 24 * 20);
  });

  test('days still to come cannot be solved', () async {
    expect(await challenges.solve(25), 0);
    expect(await challenges.solve(0), 0);
    expect(store.savedInventory.coins, 5);
  });

  test(
    'a new month starts empty; missed days of the last one are gone',
    () async {
      await challenges.solve(24);
      now = DateTime(2027, 1, 2, 8);
      final month = await challenges.thisMonth();
      expect(month.solved, isEmpty);
      expect(month.target, 2);
      expect(
        await challenges.solve(31),
        0,
        reason: 'January 2 has passed no 31',
      );
    },
  );

  test(
    'the phone date set back before a day solved closes the challenge',
    () async {
      await challenges.solve(24);
      now = DateTime(2026, 12, 20, 12);
      final month = await challenges.thisMonth();
      expect(month.closed, isTrue);
      expect(month.target, isNull);
      expect(month.todayOpen, isFalse);
      expect(await challenges.solve(19), 0);
      now = DateTime(2026, 12, 25, 9);
      expect((await challenges.thisMonth()).target, 25);
    },
  );

  test('the cup collection lists this month and the months played', () async {
    store.savedInventory = Inventory(
      received: {
        DailyChallenges.sourceOf(2026, 11): (1 << 30) - 1,
        DailyChallenges.sourceOf(2026, 9): (1 << 14) - 1,
        'daily_reward': 20400,
      },
    );
    final months = await challenges.months();
    expect([for (final m in months) m.month], [12, 11, 9]);
    expect(months[1].stars, 30);
    expect(months[1].cup, ChallengeCup.gold, reason: 'November has 30 days');
    expect(months[2].cup, ChallengeCup.bronze);
    expect(months[0].cup, ChallengeCup.none);
  });

  test('each day has its own level, far past the main run', () {
    final a = DailyChallenges.levelNumberOf(2026, 12, 24);
    final b = DailyChallenges.levelNumberOf(2026, 12, 25);
    expect(b, a + 1);
    expect(a, greaterThan(1000000));
  });
}
