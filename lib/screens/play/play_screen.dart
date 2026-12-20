import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/ad_service.dart';
import '../../app_services.dart';
import '../../engine/legacy/commands/booster_commands.dart';
import '../../engine/legacy/commands/booster_kind.dart';
import '../../engine/legacy/commands/revive_command.dart';
import '../../engine/legacy/level/level_source.dart';
import '../../engine/legacy/level/level_spec.dart';
import '../../engine/legacy/simulation/game_status.dart';
import '../../game/arena_game.dart';
import '../../premium/shop_state.dart';
import 'level_assets.dart';
import 'play_cubit.dart';
import 'play_feedback.dart';
import 'play_state.dart';
import 'prototype_tuning.dart';
import 'widgets/booster_bar_widget.dart';
import 'widgets/hud_widget.dart';
import 'widgets/play_overlay_widget.dart';
import 'widgets/shop_sheet_widget.dart';
import 'widgets/tuning_sheet_widget.dart';

/// The play screen (roadmap 5): HUD, the Flame arena, the booster bar and
/// the cards for unlocks, wins and jams. Levels follow the saved progress.
/// Tapping the coins opens the shop; a long press on the progress bar opens
/// the prototype's tuning sheet.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  AppServices get _services => widget.services;
  late final PlayCubit _cubit = PlayCubit(
    store: _services.store,
    ads: _services.ads,
    economy: _services.economy,
  );
  late final PlayFeedback _feedback = PlayFeedback(
    settings: () => _cubit.state.settings,
    engine: _services.sound,
  );
  StreamSubscription<ShopState>? _shopSub;
  LevelSource? _source;
  ArenaGame? _game;
  LevelSpec? _spec;
  PrototypeTuning _tuning = const PrototypeTuning();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _shopSub?.cancel();
    _cubit.close();
    super.dispose();
  }

  Future<void> _load() async {
    _source = await const LevelAssets().load(rootBundle);
    await _cubit.load();
    final shop = _services.shop;
    if (shop != null) {
      _shopSub = shop.stream.listen(_claimPacks);
      await _claimPacks(shop.state);
    }
    await _openLevel(_cubit.state.levelNumber);
  }

  /// Adds booster packs paid for in the shop to the inventory.
  Future<void> _claimPacks(ShopState shop) async {
    final packs = shop.premium.unclaimedPacks;
    if (packs == 0) return;
    await _cubit.grantPacks(packs);
    await _services.shop?.claimPacks(packs);
    _feedback.coins();
  }

  /// Builds [levelNumber] off the UI thread (past the seed list the solver
  /// runs) and starts it.
  Future<void> _openLevel(int levelNumber) async {
    final spec = await compute(_source!.specFor, levelNumber);
    if (!mounted) return;
    setState(() {
      _spec = spec;
      final game = _game;
      if (game == null) {
        _game = ArenaGame(
          spec: spec,
          config: _tuning.toConfig(),
          onCue: _feedback.cue,
        )..revision.addListener(_onTick);
      } else {
        game.start(spec, _tuning.toConfig());
      }
      _game!.speed = _cubit.state.speed;
    });
    _services.analytics.levelStart(levelNumber);
  }

  /// Tells the cubit when the engine says the level is won or jammed.
  void _onTick() {
    final game = _game!;
    final status = game.level.status;
    if (_cubit.state.phase != PlayPhase.playing) return;
    final levelNumber = _cubit.state.levelNumber;
    final ticks = game.level.tick;
    if (status == GameStatus.won) {
      _feedback.won();
      _services.analytics.levelWin(levelNumber, ticks: ticks, taps: game.taps);
      _cubit.won();
    }
    if (status == GameStatus.jammed) {
      _feedback.jammed();
      _services.analytics.jam(levelNumber, ticks: ticks, taps: game.taps);
      _cubit.jammed();
    }
  }

  /// False, with a notice, when the rewarded ad of [placement] is not
  /// loaded yet.
  bool _adReady(AdPlacement placement) {
    final ads = _services.ads;
    if (!ads.isEnabled || ads.isReady(placement)) return true;
    _tell('Quảng cáo chưa sẵn sàng, thử lại sau ít phút.');
    return false;
  }

  Future<void> _doubleCoins() async {
    if (!_adReady(AdPlacement.doubleCoins)) return;
    if (await _cubit.doubleCoins()) _feedback.coins();
  }

  void _restart() {
    _cubit.restart();
    _game?.start(_spec!, _tuning.toConfig());
    _services.analytics.levelStart(_cubit.state.levelNumber);
  }

  /// After a win: maybe an interstitial, then the next level.
  Future<void> _next() async {
    await _services.ads.onLevelCompleteExit(_cubit.state.levelNumber);
    await _cubit.nextLevel();
    await _openLevel(_cubit.state.levelNumber);
  }

  Future<void> _revive({required bool byAd}) async {
    if (byAd && !_adReady(AdPlacement.revive)) return;
    final paid = byAd
        ? await _cubit.reviveWithAd()
        : await _cubit.reviveWithCoins();
    if (!paid) return;
    const ReviveCommand().apply(_game!.level);
    _services.analytics.revive(_cubit.state.levelNumber, byAd: byAd);
  }

  Future<void> _useBooster(BoosterKind kind) async {
    final world = _game!.level;
    if (!const BoosterCommands().canApply(world, kind)) {
      _tell('Chưa dùng được booster này lúc này.');
      return;
    }
    if (!await _cubit.payForBooster(kind)) {
      _tell('Không đủ xu.');
      return;
    }
    const BoosterCommands().apply(world, kind);
    _feedback.booster();
    _services.analytics.boosterUse(_cubit.state.levelNumber, kind);
    _game!.revision.value++;
  }

  void _tell(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
      );
  }

  void _openShop() {
    final shop = _services.shop;
    if (shop == null) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => ShopSheetWidget(
        shop: shop,
        ads: _services.ads,
        economy: _services.economy,
      ),
    );
  }

  Future<void> _openTuning() async {
    final tuning = await showModalBottomSheet<PrototypeTuning>(
      context: context,
      builder: (_) => TuningSheetWidget(initial: _tuning),
    );
    if (tuning == null) return;
    _tuning = tuning;
    _restart();
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    return Scaffold(
      backgroundColor: const Color(0xFF9CC57A),
      body: SafeArea(
        child: game == null
            ? const Center(child: CircularProgressIndicator())
            : BlocBuilder<PlayCubit, PlayState>(
                bloc: _cubit,
                builder: (context, state) => _playing(context, game, state),
              ),
      ),
    );
  }

  Widget _playing(BuildContext context, ArenaGame game, PlayState state) {
    game
      ..devicePixelRatio = MediaQuery.devicePixelRatioOf(context)
      ..paused = state.unlocked != null;
    final economy = _cubit.economy;
    return Column(
      children: [
        HudWidget(
          game: game,
          levelNumber: state.levelNumber,
          coins: state.inventory.coins,
          speed: state.speed,
          sound: state.settings.sound,
          onSoundToggle: _cubit.toggleSound,
          onShop: _openShop,
          onRestart: _restart,
          onTuning: _openTuning,
          onSpeedToggle: () {
            game.speed = state.speed == 1 ? 2 : 1;
            _cubit.setSpeed(game.speed);
          },
        ),
        Expanded(
          child: Stack(
            children: [
              GameWidget(game: game),
              PlayOverlayWidget(
                state: state,
                cubit: _cubit,
                onNext: _next,
                onDouble: _doubleCoins,
                onRevive: _revive,
                onRestart: _restart,
              ),
            ],
          ),
        ),
        BoosterBarWidget(
          countOf: state.inventory.countOf,
          unlockLevelOf: (kind) =>
              _cubit.isUnlocked(kind) ? null : economy.unlockLevels[kind],
          price: economy.boosterPrice,
          onUse: _useBooster,
        ),
      ],
    );
  }
}
