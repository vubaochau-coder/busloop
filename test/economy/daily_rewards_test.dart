import 'package:busloop/economy/wallet.dart';
import 'package:busloop/data/daily_reward.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/daily_prize.dart';
import 'package:busloop/economy/daily_rewards.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryGameStore store;
  late DateTime now;
  late DailyRewards rewards;

  setUp(() {
    store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 2, levelsWon: 1),
      savedInventory: const Inventory(coins: 5),
    );
    now = DateTime(2026, 12, 22, 9);
    rewards = DailyRewards(
      store: store,
      wallet: Wallet(store),
      economy: const EconomyConfig(),
      clock: () => now,
    );
  });

  test('the round has seven days, a big prize on the last', () {
    const prizes = EconomyConfig.defaultDailyPrizes;
    expect(prizes, hasLength(7));
    expect(prizes.last.coins, greaterThan(prizes.first.coins));
    // Coins only, kept below the coins of a week of play.
    expect(prizes.every((prize) => prize.boosters.isEmpty), isTrue);
    expect(prizes.fold(0, (sum, prize) => sum + prize.coins), 175);
  });

  test('nothing is offered before level 1 is won', () async {
    store.savedProgress = const Progress();
    expect(await rewards.todayIndex(), isNull);
    expect(await rewards.claim(), isNull);
    expect(store.savedInventory.coins, 5);
  });

  test('day 1 gives its coins once a day', () async {
    expect(await rewards.todayIndex(), 0);
    expect(await rewards.claim(), const DailyPrize(coins: 10));
    expect(store.savedInventory.coins, 15);
    expect(store.savedDailyReward.claims, 1);
    now = DateTime(2026, 12, 22, 23, 59);
    expect(await rewards.todayIndex(), isNull);
    expect(await rewards.claim(), isNull);
    expect(store.savedInventory.coins, 15);
  });

  test(
    'the next calendar day gives the next prize, even after midnight',
    () async {
      await rewards.claim();
      now = DateTime(2026, 12, 23, 0, 1);
      expect(await rewards.todayIndex(), 1);
      await rewards.claim();
      expect(store.savedInventory.coins, 5 + 10 + 10);
    },
  );

  test('a double tap gives the prize once', () async {
    final given = await Future.wait([rewards.claim(), rewards.claim()]);
    expect(given.whereType<DailyPrize>(), hasLength(1));
    expect(store.savedInventory.coins, 5 + 10);
  });

  test('app closed right after the prize was saved: not given again', () async {
    await rewards.claim();
    now = now.add(const Duration(days: 1));
    final before = store.savedDailyReward;
    await rewards.claim();
    final coins = store.savedInventory.coins;
    final after = store.savedDailyReward;
    // The claim itself did not reach the disk.
    store.savedDailyReward = before;
    final again = DailyRewards(
      store: store,
      wallet: Wallet(store),
      economy: const EconomyConfig(),
      clock: () => now,
    );
    expect(await again.claim(), isNull);
    expect(store.savedInventory.coins, coins);
    now = now.add(const Duration(days: 1));
    await again.claim();
    expect(store.savedDailyReward.claims, after.claims + 1);
  });

  test('a missed day starts the round over at day 1', () async {
    store.savedDailyReward = DailyReward(
      lastDay: DailyRewards.dayOf(DateTime(2026, 12, 20)),
      claims: 5,
    );
    expect(await rewards.round(), (claimed: 0, canClaim: true));
    expect(await rewards.claim(), const DailyPrize(coins: 10));
    expect(store.savedDailyReward.claims, 1);
  });

  test('claiming yesterday keeps the streak going', () async {
    store.savedDailyReward = DailyReward(
      lastDay: DailyRewards.dayOf(DateTime(2026, 12, 21)),
      claims: 5,
    );
    expect(await rewards.todayIndex(), 5);
  });

  test('a date set back before the last claim gives nothing', () async {
    await rewards.claim();
    now = DateTime(2026, 12, 20);
    expect(await rewards.todayIndex(), isNull);
  });

  DailyReward yesterday(int claims) => DailyReward(
    lastDay: DailyRewards.dayOf(DateTime(2026, 12, 21)),
    claims: claims,
  );

  // The default round is coins only; a config may still give boosters.
  DailyRewards withBoosters() => DailyRewards(
    store: store,
    wallet: Wallet(store),
    economy: const EconomyConfig(
      dailyPrizes: [
        DailyPrize(boosters: {BoosterKind.crane: 1}),
        DailyPrize(coins: 100, boosters: {BoosterKind.recolor: 1}),
      ],
    ),
    clock: () => now,
  );

  test('a booster day adds boosters', () async {
    await withBoosters().claim();
    expect(store.savedInventory.countOf(BoosterKind.crane), 1);
    expect(store.savedInventory.coins, 5);
  });

  test('watching an ad gives the prize twice over', () async {
    store.savedDailyReward = yesterday(1);
    expect(
      await withBoosters().claim(factor: 2),
      const DailyPrize(coins: 200, boosters: {BoosterKind.recolor: 2}),
    );
    expect(store.savedInventory.coins, 205);
    expect(store.savedInventory.countOf(BoosterKind.recolor), 2);
  });

  test('after day 7 the round starts again at day 1', () async {
    store.savedDailyReward = yesterday(7);
    expect(await rewards.todayIndex(), 0);
  });

  test('the calendar day follows the local date', () {
    final day = DailyRewards.dayOf(DateTime(2026, 12, 22));
    expect(DailyRewards.dayOf(DateTime(2026, 12, 22, 23, 59)), day);
    expect(DailyRewards.dayOf(DateTime(2026, 12, 23)), day + 1);
    expect(DailyRewards.dayOf(DateTime(2027, 3, 1)), day + 69);
  });

  test('the round shows the days claimed, today included', () async {
    expect(await rewards.round(), (claimed: 0, canClaim: true));
    await rewards.claim();
    expect(await rewards.round(), (claimed: 1, canClaim: false));
    store.savedProgress = const Progress();
    expect(await rewards.round(), isNull);
  });

  test('day 7 claimed today shows the whole round done', () async {
    store.savedDailyReward = yesterday(6);
    await rewards.claim();
    expect(await rewards.round(), (claimed: 7, canClaim: false));
    now = DateTime(2026, 12, 23);
    expect(await rewards.round(), (claimed: 0, canClaim: true));
  });
}
