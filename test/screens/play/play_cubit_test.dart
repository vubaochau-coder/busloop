import 'package:busloop/ads/rewarded_ads.dart';
import 'package:busloop/ads/rewarded_placement.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/data/settings.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/screens/play/play_cubit.dart';
import 'package:busloop/screens/play/play_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ads that pay out or not, counting how often they were shown.
final class FakeAds implements RewardedAds {
  FakeAds({this.reward = true});

  bool reward;
  final shown = <RewardedPlacement>[];

  @override
  Future<bool> show(RewardedPlacement placement) async {
    shown.add(placement);
    return reward;
  }
}

Future<PlayCubit> loaded(MemoryGameStore store, {RewardedAds? ads}) async {
  final cubit = PlayCubit(store: store, ads: ads ?? FakeAds());
  await cubit.load();
  return cubit;
}

void main() {
  test('a new player starts on level 1 with nothing', () async {
    final cubit = await loaded(MemoryGameStore());
    expect(cubit.state.phase, PlayPhase.playing);
    expect(cubit.state.levelNumber, 1);
    expect(cubit.state.inventory.coins, 0);
    expect(cubit.state.unlocked, isNull);
    expect(cubit.isUnlocked(BoosterKind.clearCurb), isFalse);
  });

  test('a win pays coins once and saves the next level', () async {
    final store = MemoryGameStore();
    final cubit = await loaded(store);
    await Future.wait([cubit.won(), cubit.won()]);
    expect(cubit.state.phase, PlayPhase.won);
    expect(cubit.state.inventory.coins, 10);
    expect(store.savedProgress.levelNumber, 2);
    expect(store.savedProgress.levelsWon, 1);
    expect(await cubit.doubleCoins(), isTrue);
    expect(cubit.state.inventory.coins, 20);
    expect(await cubit.doubleCoins(), isFalse, reason: 'only once');
    await cubit.nextLevel();
    expect(cubit.state.levelNumber, 2);
    expect(cubit.state.phase, PlayPhase.playing);
  });

  test('reaching level 3 unlocks Hốt Hàng Đáy with 2 free', () async {
    final store = MemoryGameStore(
      savedProgress: const Progress(levelNumber: 2),
    );
    final cubit = await loaded(store);
    await cubit.won();
    await cubit.nextLevel();
    expect(cubit.state.unlocked, BoosterKind.clearCurb);
    expect(cubit.state.inventory.countOf(BoosterKind.clearCurb), 2);
    cubit.unlockSeen();
    expect(cubit.state.unlocked, isNull);
    // Coming back later does not give the gift again.
    final again = await loaded(store);
    expect(again.state.inventory.countOf(BoosterKind.clearCurb), 2);
    expect(again.state.unlocked, isNull);
  });

  test('a player past several unlock levels gets every gift', () async {
    final cubit = await loaded(
      MemoryGameStore(savedProgress: const Progress(levelNumber: 9)),
    );
    for (final kind in BoosterKind.values) {
      expect(cubit.state.inventory.countOf(kind), 2, reason: kind.name);
    }
  });

  test('the first revive is an ad, then coins', () async {
    final ads = FakeAds();
    final store = MemoryGameStore(savedInventory: const Inventory(coins: 200));
    final cubit = await loaded(store, ads: ads);
    await cubit.jammed();
    expect(cubit.state.phase, PlayPhase.jammed);
    expect(await cubit.reviveWithAd(), isTrue);
    expect(ads.shown, [RewardedPlacement.revive]);
    expect(cubit.state.phase, PlayPhase.playing);
    await cubit.jammed();
    expect(await cubit.reviveWithAd(), isFalse, reason: 'ad already used');
    expect(await cubit.reviveWithCoins(), isTrue);
    expect(cubit.state.inventory.coins, 50);
    await cubit.jammed();
    expect(await cubit.reviveWithCoins(), isFalse, reason: 'not enough');
    expect(store.savedProgress.jams, 3);
    expect(store.savedProgress.revives, 2);
  });

  test('an ad that does not pay out does not revive', () async {
    final cubit = await loaded(MemoryGameStore(), ads: FakeAds(reward: false));
    await cubit.jammed();
    expect(await cubit.reviveWithAd(), isFalse);
    expect(cubit.state.phase, PlayPhase.jammed);
    expect(cubit.state.adReviveUsed, isFalse);
  });

  test(
    'boosters: owned first, then bought with coins, locked refused',
    () async {
      final store = MemoryGameStore(
        savedProgress: const Progress(levelNumber: 3),
        savedInventory: const Inventory(
          coins: 150,
          gifted: {BoosterKind.clearCurb},
          boosters: {BoosterKind.clearCurb: 1},
        ),
      );
      final cubit = await loaded(store);
      expect(await cubit.payForBooster(BoosterKind.clearCurb), isTrue);
      expect(cubit.state.inventory.countOf(BoosterKind.clearCurb), 0);
      expect(cubit.state.inventory.coins, 150);
      expect(await cubit.payForBooster(BoosterKind.clearCurb), isTrue);
      expect(cubit.state.inventory.coins, 50);
      expect(await cubit.payForBooster(BoosterKind.clearCurb), isFalse);
      expect(await cubit.payForBooster(BoosterKind.shuffleLanes), isFalse);
      expect(store.savedInventory.coins, 50);
    },
  );

  test('a booster used during a jam resumes play', () async {
    final cubit = await loaded(
      MemoryGameStore(
        savedProgress: const Progress(levelNumber: 5),
        savedInventory: const Inventory(coins: 0),
      ),
    );
    await cubit.jammed();
    expect(await cubit.payForBooster(BoosterKind.extraLoopPlace), isTrue);
    expect(cubit.state.phase, PlayPhase.playing);
  });

  test('restart gives the ad revive back; settings are saved', () async {
    final store = MemoryGameStore();
    final cubit = await loaded(store);
    await cubit.jammed();
    await cubit.reviveWithAd();
    cubit.restart();
    expect(cubit.state.adReviveUsed, isFalse);
    await cubit.setSpeed(2);
    await cubit.toggleSound();
    await cubit.toggleHaptics();
    expect(
      store.savedSettings,
      const Settings(speed: 2, sound: false, haptics: false),
    );
    expect((await loaded(store)).state.speed, 2);
  });
}
