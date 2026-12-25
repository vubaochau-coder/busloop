import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/ad_service.dart';
import '../../ads/rewarded_gate.dart';
import '../../data/game_store.dart';
import '../../data/inventory.dart';
import '../../data/mechanic.dart';
import '../../data/progress.dart';
import '../../data/unfinished_level.dart';
import '../../economy/challenge_day.dart';
import '../../economy/daily_challenges.dart';
import '../../economy/economy_config.dart';
import '../../economy/wallet.dart';
import '../../economy/wallet_change.dart';
import '../../engine/commands/booster_kind.dart';
import '../../engine/level/daily_level.dart';
import '../../engine/level/level_spec.dart';
import '../../engine/rules/board.dart';
import 'play_state.dart';

/// The rules around a level (roadmap 4.6, 4.7, 10): coins, boosters, revive,
/// unlocks and saved progress. What happens on the board is the engine's
/// job; the screen applies the engine command once this cubit agrees.
/// Coins and boosters change only through the [wallet]; the state follows
/// it, also for changes made elsewhere (a pack bought in the Play Store).
class PlayCubit extends Cubit<PlayState> {
  PlayCubit({
    required this.store,
    required this.wallet,
    required this.ads,
    this.economy = const EconomyConfig(),
    this.challenges,
    ChallengeDay? challenge,
  }) : super(PlayState(challenge: challenge));

  final GameStore store;
  final Wallet wallet;
  final AdService ads;
  final EconomyConfig economy;

  /// Gives the coins of a daily challenge day solved; needed to play one.
  final DailyChallenges? challenges;

  Progress _progress = const Progress();
  StreamSubscription<Inventory>? _walletSub;

  /// The level [load] found left before its end, until the screen opens it.
  UnfinishedLevel? _unfinished;

  /// Whether the board opened was left with its jam card showing.
  bool _jamCounted = false;

  /// Reads the saved game and starts the current level, or the level of
  /// the daily challenge day played, as it was left if it was.
  Future<void> load() async {
    _walletSub ??= wallet.changes.listen(_show);
    _progress = await store.progress();
    final inventory = await wallet.load();
    final levelNumber = state.challenge?.levelNumber ?? _progress.levelNumber;
    emit(state.copyWith(levelNumber: levelNumber, inventory: inventory));
    await _dropStale(levelNumber);
    final unfinished = await store.unfinishedLevel(levelNumber);
    await _startLevel(levelNumber);
    if (unfinished == null) return;
    _unfinished = unfinished;
    _jamCounted = unfinished.jammed;
    emit(state.copyWith(adReviveUsed: unfinished.adReviveUsed));
  }

  /// Forgets the levels that can no longer be gone on with: of the main
  /// run every level but the current one, of the daily challenge the days
  /// of past months.
  Future<void> _dropStale(int levelNumber) {
    final day = state.challenge;
    if (day == null) {
      return store.dropUnfinishedLevels(
        (n) => n < DailyLevel.firstLevelNumber && n != levelNumber,
      );
    }
    final first = DailyChallenges.levelNumberOf(day.year, day.month, 1);
    return store.dropUnfinishedLevels(
      (n) => n >= DailyLevel.firstLevelNumber && n < first,
    );
  }

  /// The level to go on with, once; `null` when it starts afresh.
  UnfinishedLevel? takeUnfinished() {
    final unfinished = _unfinished;
    _unfinished = null;
    return unfinished;
  }

  /// Saves [board] as [level] stands now, after [taps] and [seconds] of
  /// play: after every change, so that nothing is lost however the app ends.
  Future<void> keep(LevelSpec level, Board board, int taps, int seconds) async {
    final jammed = state.phase == PlayPhase.jammed;
    if (state.phase != PlayPhase.playing && !jammed) return;
    if (!jammed) _jamCounted = false;
    await store.saveUnfinishedLevel(
      UnfinishedLevel(
        levelNumber: state.levelNumber,
        level: level,
        board: board,
        adReviveUsed: state.adReviveUsed,
        jammed: jammed,
        taps: taps,
        seconds: seconds,
      ),
    );
  }

  Future<void> _dropLevel() {
    final levelNumber = state.levelNumber;
    return store.dropUnfinishedLevels((n) => n == levelNumber);
  }

  /// The level is won: coins, and the saved level moves on (a daily
  /// challenge day is marked solved instead). The phase changes first, so
  /// a second call while saving does nothing.
  Future<void> won() async {
    if (state.phase != PlayPhase.playing) return;
    final challenge = state.challenge;
    if (challenge != null) return _wonChallenge(challenge);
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
    await _dropLevel();
    _show(await wallet.apply(WalletChange(coins: coins)));
  }

  /// A daily challenge day is won: its coins, once (none on a day already
  /// solved); the main run of levels does not move.
  Future<void> _wonChallenge(ChallengeDay challenge) async {
    emit(state.copyWith(phase: PlayPhase.won, winCoins: 0));
    final coins = await challenges!.solve(challenge.day);
    await _dropLevel();
    _show(wallet.inventory);
    emit(state.copyWith(winCoins: coins, coinsDoubled: false));
  }

  /// Watches an ad to multiply the last win's coins, once.
  Future<bool> doubleCoins() async {
    if (state.phase != PlayPhase.won || state.coinsDoubled) return false;
    if (state.winCoins == 0) return false;
    if (!await watchRewardedAd(ads, AdPlacement.doubleCoins)) return false;
    final extra = state.winCoins * (economy.winAdMultiplier - 1);
    _show(await wallet.apply(WalletChange(coins: extra)));
    emit(state.copyWith(coinsDoubled: true, winCoins: state.winCoins + extra));
    return true;
  }

  /// The level is jammed: the jam card shows. False when it is a jam from
  /// before the level was left, already counted.
  bool jammed() {
    if (state.phase != PlayPhase.playing) return false;
    emit(state.copyWith(phase: PlayPhase.jammed));
    if (_jamCounted) return false;
    _progress = _progress.copyWith(jams: _progress.jams + 1);
    unawaited(store.saveProgress(_progress));
    return true;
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
    final paid = await wallet.apply(WalletChange(coins: -economy.revivePrice));
    if (paid == null) return false;
    _show(paid);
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
    final paid = await wallet.update(
      (inventory) => inventory.countOf(kind) > 0
          ? WalletChange(boosters: {kind: -1})
          : WalletChange(coins: -economy.boosterPrice),
    );
    if (paid == null) return false;
    _show(paid);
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
      final paid = await wallet.apply(WalletChange(coins: -economy.bayPrice));
      if (paid == null) return false;
      _show(paid);
    }
    emit(state.copyWith(phase: PlayPhase.playing));
    return true;
  }

  /// After a win: the next level.
  Future<void> nextLevel() => _startLevel(_progress.levelNumber);

  /// The same level from the start (a fresh ad revive too).
  void restart() {
    _jamCounted = false;
    unawaited(_dropLevel());
    emit(state.copyWith(phase: PlayPhase.playing, adReviveUsed: false));
  }

  /// The unlock announcement was seen.
  void unlockSeen() => emit(state.copyWith(unlocked: () => null));

  /// Mechanics of the level on screen still to explain, after the one
  /// whose card shows.
  final List<Mechanic> _mechanicsAhead = [];

  /// [level] is on screen: every mechanic in it the player has not met yet
  /// gets its card, one after the other, each saved as seen once it shows
  /// (roadmap 4.9). Daily challenges count too: they can bring several
  /// mechanics at once, before their level.
  Future<void> meet(LevelSpec level) async {
    _mechanicsAhead
      ..clear()
      ..addAll(
        [
          if (level.buses.any((bus) => bus.hidden)) Mechanic.hiddenBus,
          if (level.keys.isNotEmpty) Mechanic.lockedBus,
          if (level.barriers.isNotEmpty) Mechanic.barrier,
        ].where((mechanic) => !_progress.mechanicsSeen.contains(mechanic)),
      );
    await _nextMechanic();
  }

  /// The mechanic card was read: the next one shows, if any.
  Future<void> mechanicSeen() => _nextMechanic();

  Future<void> _nextMechanic() async {
    if (_mechanicsAhead.isEmpty) {
      emit(state.copyWith(mechanic: () => null));
      return;
    }
    final mechanic = _mechanicsAhead.removeAt(0);
    emit(state.copyWith(mechanic: () => mechanic));
    _progress = _progress.copyWith(
      mechanicsSeen: {..._progress.mechanicsSeen, mechanic},
    );
    await store.saveProgress(_progress);
  }

  /// Starts [levelNumber], giving the gift of every booster unlocked by now
  /// and not given yet (also for players who skipped an unlock level).
  Future<void> _startLevel(int levelNumber) async {
    BoosterKind? unlocked;
    _show(
      await wallet.update((inventory) {
        final gifts = [
          for (final kind in BoosterKind.values)
            if (economy.isUnlocked(kind, levelNumber) &&
                !inventory.gifted.contains(kind))
              kind,
        ];
        if (gifts.isEmpty) return null;
        unlocked = gifts.last;
        return WalletChange(
          boosters: {for (final kind in gifts) kind: economy.unlockGift},
          gifted: gifts.toSet(),
        );
      }),
    );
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

  /// Shows the coins and boosters as the wallet saved them.
  void _show(Inventory? inventory) {
    if (inventory != null && !isClosed) {
      emit(state.copyWith(inventory: inventory));
    }
  }

  @override
  Future<void> close() async {
    await _walletSub?.cancel();
    return super.close();
  }
}
