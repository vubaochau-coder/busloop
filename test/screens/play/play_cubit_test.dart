import 'package:busloop/ads/ad_service.dart';
import 'package:flutter/foundation.dart';
import 'package:busloop/data/inventory.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/data/progress.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:busloop/screens/play/play_cubit.dart';
import 'package:busloop/screens/play/play_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Ads that pay out or not, counting how often they were shown.
final class FakeAds extends AdService {
  FakeAds({this.reward = true});

  bool reward;
  final shown = <AdPlacement>[];

  @override
  bool get isEnabled => true;

  @override
  bool isReady(AdPlacement placement) => true;

  @override
  ValueListenable<bool> get privacyOptionsRequired => ValueNotifier(false);

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> showRewarded(AdPlacement placement) async {
    shown.add(placement);
    return reward;
  }

  @override
  Future<void> onLevelCompleteExit(int levelNumber) async {}

  @override
  Future<void> showPrivacyOptions() async {}
}

Future<PlayCubit> loaded(MemoryGameStore store, {AdService? ads}) async {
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
    expect(cubit.isUnlocked(BoosterKind.crane), isFalse);
  });

  test('the inventory is read again after the shop', () async {
    final store = MemoryGameStore(savedInventory: const Inventory(coins: 300));
    final cubit = await loaded(store);
    store.savedInventory = const Inventory(
      coins: 30,
      boosters: {BoosterKind.crane: 3},
    );
    await cubit.reloadInventory();
    expect(cubit.state.inventory.coins, 30);
    expect(cubit.state.inventory.countOf(BoosterKind.crane), 3);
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
    expect(cubit.state.unlocked, BoosterKind.crane);
    expect(cubit.state.inventory.countOf(BoosterKind.crane), 2);
    cubit.unlockSeen();
    expect(cubit.state.unlocked, isNull);
    // Coming back later does not give the gift again.
    final again = await loaded(store);
    expect(again.state.inventory.countOf(BoosterKind.crane), 2);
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
    expect(ads.shown, [AdPlacement.revive]);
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
          gifted: {BoosterKind.crane},
          boosters: {BoosterKind.crane: 1},
        ),
      );
      final cubit = await loaded(store);
      expect(cubit.canPayFor(BoosterKind.crane), isTrue);
      expect(cubit.canPayFor(BoosterKind.recolor), isFalse, reason: 'locked');
      expect(await cubit.payForBooster(BoosterKind.crane), isTrue);
      expect(cubit.state.inventory.countOf(BoosterKind.crane), 0);
      expect(cubit.state.inventory.coins, 150);
      expect(await cubit.payForBooster(BoosterKind.crane), isTrue);
      expect(cubit.state.inventory.coins, 50);
      expect(cubit.canPayFor(BoosterKind.crane), isFalse, reason: 'no coins');
      expect(await cubit.payForBooster(BoosterKind.crane), isFalse);
      expect(await cubit.payForBooster(BoosterKind.recolor), isFalse);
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
    expect(await cubit.payForBooster(BoosterKind.crane), isTrue);
    expect(cubit.state.phase, PlayPhase.playing);
  });

  test('a locked bay costs coins, or an ad when short of them', () async {
    final ads = FakeAds();
    final store = MemoryGameStore(savedInventory: const Inventory(coins: 150));
    final cubit = await loaded(store, ads: ads);
    expect(cubit.bayByAd, isFalse);
    expect(await cubit.payForBay(), isTrue);
    expect(cubit.state.inventory.coins, 50);
    expect(store.savedInventory.coins, 50);
    expect(ads.shown, isEmpty);
    expect(cubit.bayByAd, isTrue);
    expect(await cubit.payForBay(), isTrue);
    expect(cubit.state.inventory.coins, 50);
    expect(ads.shown, [AdPlacement.openBay]);
    ads.reward = false;
    expect(await cubit.payForBay(), isFalse);
  });

  test('a bay opened during a jam resumes play', () async {
    final cubit = await loaded(
      MemoryGameStore(savedInventory: const Inventory(coins: 100)),
    );
    await cubit.jammed();
    expect(await cubit.payForBay(), isTrue);
    expect(cubit.state.phase, PlayPhase.playing);
    expect(cubit.state.inventory.coins, 0);
  });

  test('restart gives the ad revive back', () async {
    final store = MemoryGameStore();
    final cubit = await loaded(store);
    await cubit.jammed();
    await cubit.reviveWithAd();
    cubit.restart();
    expect(cubit.state.adReviveUsed, isFalse);
  });

  test('a bought booster pack adds boosters of every kind and coins', () async {
    final store = MemoryGameStore();
    final cubit = await loaded(store);
    await cubit.grantPacks(2);
    for (final kind in BoosterKind.values) {
      expect(cubit.state.inventory.countOf(kind), 6);
    }
    expect(cubit.state.inventory.coins, 600);
    expect(store.savedInventory.coins, 600);
  });

  test('the coins given with Premium are added and saved', () async {
    final store = MemoryGameStore();
    final cubit = await loaded(store);
    await cubit.grantCoins(500);
    expect(cubit.state.inventory.coins, 500);
    expect(store.savedInventory.coins, 500);
  });
}
