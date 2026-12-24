import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/economy/challenge_day.dart';
import 'package:busloop/economy/daily_challenges.dart';
import 'package:busloop/economy/economy_config.dart';
import 'package:busloop/economy/wallet.dart';
import 'package:busloop/screens/play/play_cubit.dart';
import 'package:busloop/screens/play/play_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'play_cubit_test.dart' show FakeAds;

void main() {
  late MemoryGameStore store;
  late PlayCubit cubit;
  late FakeAds ads;
  const day = ChallengeDay(year: 2026, month: 12, day: 23, catchUp: true);

  setUp(() async {
    store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 12, levelsWon: 11),
      savedInventory: const Inventory(coins: 5),
    );
    final wallet = Wallet(store);
    ads = FakeAds();
    cubit = PlayCubit(
      store: store,
      wallet: wallet,
      ads: ads,
      challenges: DailyChallenges(
        store: store,
        wallet: wallet,
        economy: const EconomyConfig(),
        clock: () => DateTime(2026, 12, 24, 17),
      ),
      challenge: day,
    );
    await cubit.load();
  });

  test('plays the level of the day, not the saved one', () {
    expect(cubit.state.levelNumber, day.levelNumber);
    expect(cubit.state.challenge, day);
  });

  test('a win gives 20 coins and the star, the main run stays', () async {
    await cubit.won();
    expect(cubit.state.phase, PlayPhase.won);
    expect(cubit.state.winCoins, 20);
    expect(store.savedInventory.coins, 25);
    expect(store.savedProgress.levelNumber, 12);
    expect(store.savedProgress.levelsWon, 11);
    expect(
      store.savedInventory.receivedOf(DailyChallenges.sourceOf(2026, 12)),
      1 << 22,
    );
  });

  test('an ad doubles the coins of the day', () async {
    await cubit.won();
    expect(await cubit.doubleCoins(), isTrue);
    expect(cubit.state.winCoins, 40);
    expect(store.savedInventory.coins, 45);
    expect(await cubit.doubleCoins(), isFalse);
  });

  test('a day already solved gives nothing, nothing to double', () async {
    await cubit.won();
    cubit.restart();
    await cubit.won();
    expect(cubit.state.winCoins, 0);
    expect(store.savedInventory.coins, 25);
    expect(await cubit.doubleCoins(), isFalse);
    expect(ads.shown, isEmpty);
  });
}
