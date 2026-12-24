import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/ad_service.dart';
import '../../ads/rewarded_gate.dart';
import '../../data/game_store.dart';
import '../../data/inventory.dart';
import '../../data/progress.dart';
import '../../economy/economy_config.dart';
import '../../engine/commands/booster_kind.dart';
import 'play_state.dart';

/// The rules around a level (roadmap 4.6, 4.7, 10): coins, boosters, revive,
/// unlocks and saved progress. What happens on the board is the engine's
/// job; the screen applies the engine command once this cubit agrees.
class PlayCubit extends Cubit<PlayState> {
  PlayCubit({
    required this.store,
    required this.ads,
    this.economy = const EconomyConfig(),
  }) : super(const PlayState());

  final GameStore store;
  final AdService ads;
  final EconomyConfig economy;

  Progress _progress = const Progress();

  /// Reads the saved game and starts the current level.
  Future<void> load() async {
    _progress = await store.progress();
    final inventory = await store.inventory();
    emit(
      state.copyWith(levelNumber: _progress.levelNumber, inventory: inventory),
    );
    await _startLevel(_progress.levelNumber);
  }

  /// The level is won: coins, and the saved level moves on. The phase
  /// changes first, so a second call while saving does nothing.
  Future<void> won() async {
    if (state.phase != PlayPhase.playing) return;
    final coins = economy.winCoins;
    emit(
      state.copyWith(
        phase: PlayPhase.won,
        winCoins: coins,
        coinsDoubled: false,
      ),
    );
    _progress = _progress.copyWith(
      levelNumber: state.levelNumber + 1,
      levelsWon: _progress.levelsWon + 1,
    );
    await store.saveProgress(_progress);
    await _saveInventory(
      state.inventory.copyWith(coins: state.inventory.coins + coins),
    );
  }

  /// Watches an ad to multiply the last win's coins, once.
  Future<bool> doubleCoins() async {
    if (state.phase != PlayPhase.won || state.coinsDoubled) return false;
    if (!await watchRewardedAd(ads, AdPlacement.doubleCoins)) return false;
    final extra = state.winCoins * (economy.winAdMultiplier - 1);
    await _saveInventory(
      state.inventory.copyWith(coins: state.inventory.coins + extra),
    );
    emit(state.copyWith(coinsDoubled: true, winCoins: state.winCoins + extra));
    return true;
  }

  /// The level is jammed: the jam card shows.
  Future<void> jammed() async {
    if (state.phase != PlayPhase.playing) return;
    emit(state.copyWith(phase: PlayPhase.jammed));
    _progress = _progress.copyWith(jams: _progress.jams + 1);
    await store.saveProgress(_progress);
  }

  /// First revive of the level: an ad. True when the board may be revived.
  Future<bool> reviveWithAd() async {
    if (state.phase != PlayPhase.jammed || state.adReviveUsed) return false;
    if (!await watchRewardedAd(ads, AdPlacement.revive)) return false;
    await _revived();
    emit(state.copyWith(phase: PlayPhase.playing, adReviveUsed: true));
    return true;
  }

  /// Later revives: [EconomyConfig.revivePrice] coins.
  Future<bool> reviveWithCoins() async {
    if (state.phase != PlayPhase.jammed) return false;
    final coins = state.inventory.coins - economy.revivePrice;
    if (coins < 0) return false;
    await _saveInventory(state.inventory.copyWith(coins: coins));
    await _revived();
    emit(state.copyWith(phase: PlayPhase.playing));
    return true;
  }

  bool isUnlocked(BoosterKind kind) =>
      economy.isUnlocked(kind, state.levelNumber);

  /// Whether a booster of [kind] is owned or affordable now.
  bool canPayFor(BoosterKind kind) =>
      isUnlocked(kind) &&
      (state.inventory.countOf(kind) > 0 ||
          state.inventory.coins >= economy.boosterPrice);

  /// Takes one booster of [kind], or buys it when none is left. True when
  /// the screen may apply it; a booster used during a jam resumes play.
  Future<bool> payForBooster(BoosterKind kind) async {
    final playable =
        state.phase == PlayPhase.playing || state.phase == PlayPhase.jammed;
    if (!playable || !isUnlocked(kind)) return false;
    final inventory = state.inventory;
    if (inventory.countOf(kind) > 0) {
      await _saveInventory(inventory.withBooster(kind, -1));
    } else if (inventory.coins >= economy.boosterPrice) {
      await _saveInventory(
        inventory.copyWith(coins: inventory.coins - economy.boosterPrice),
      );
    } else {
      return false;
    }
    emit(state.copyWith(phase: PlayPhase.playing));
    return true;
  }

  /// Whether a locked bay is paid with an ad: the player is short of
  /// [EconomyConfig.bayPrice] coins (roadmap 4.10).
  bool get bayByAd => state.inventory.coins < economy.bayPrice;

  /// Pays to open a locked bay: [EconomyConfig.bayPrice] coins, or a
  /// rewarded ad when short of them. True when the screen may open it; a
  /// bay opened during a jam resumes play.
  Future<bool> payForBay() async {
    final playable =
        state.phase == PlayPhase.playing || state.phase == PlayPhase.jammed;
    if (!playable) return false;
    if (bayByAd) {
      if (!await watchRewardedAd(ads, AdPlacement.openBay)) return false;
    } else {
      final inventory = state.inventory;
      await _saveInventory(
        inventory.copyWith(coins: inventory.coins - economy.bayPrice),
      );
    }
    emit(state.copyWith(phase: PlayPhase.playing));
    return true;
  }

  /// Adds [count] bought booster packs: boosters of every kind and coins.
  Future<void> grantPacks(int count) async {
    var inventory = state.inventory.copyWith(
      coins: state.inventory.coins + economy.packCoins * count,
    );
    for (final kind in BoosterKind.values) {
      inventory = inventory.withBooster(kind, economy.packBoosters * count);
    }
    await _saveInventory(inventory);
  }

  /// Adds [coins] (the coins given with Premium).
  Future<void> grantCoins(int coins) => _saveInventory(
    state.inventory.copyWith(coins: state.inventory.coins + coins),
  );

  /// Reads the inventory again, after the shop spent coins on boosters.
  Future<void> reloadInventory() async {
    final inventory = await store.inventory();
    if (!isClosed) emit(state.copyWith(inventory: inventory));
  }

  /// After a win: the next level.
  Future<void> nextLevel() => _startLevel(_progress.levelNumber);

  /// The same level from the start (a fresh ad revive too).
  void restart() =>
      emit(state.copyWith(phase: PlayPhase.playing, adReviveUsed: false));

  /// The unlock announcement was seen.
  void unlockSeen() => emit(state.copyWith(unlocked: () => null));

  /// Starts [levelNumber], giving the gift of every booster unlocked by now
  /// and not given yet (also for players who skipped an unlock level).
  Future<void> _startLevel(int levelNumber) async {
    var inventory = state.inventory;
    BoosterKind? unlocked;
    for (final kind in BoosterKind.values) {
      if (!economy.isUnlocked(kind, levelNumber)) continue;
      if (inventory.gifted.contains(kind)) continue;
      inventory = inventory
          .withBooster(kind, economy.unlockGift)
          .copyWith(gifted: {...inventory.gifted, kind});
      unlocked = kind;
    }
    if (inventory != state.inventory) await _saveInventory(inventory);
    emit(
      state.copyWith(
        phase: PlayPhase.playing,
        levelNumber: levelNumber,
        adReviveUsed: false,
        unlocked: () => unlocked,
      ),
    );
  }

  Future<void> _revived() async {
    _progress = _progress.copyWith(revives: _progress.revives + 1);
    await store.saveProgress(_progress);
  }

  Future<void> _saveInventory(Inventory inventory) async {
    await store.saveInventory(inventory);
    emit(state.copyWith(inventory: inventory));
  }
}
