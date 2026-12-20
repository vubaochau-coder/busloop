import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../ads/rewarded_ads.dart';
import '../../audio/app_haptics.dart';
import '../../audio/game_sound.dart';
import '../../audio/game_sound_engine.dart';
import '../../audio/sound_player.dart';
import '../../data/game_store.dart';
import '../../engine/commands/booster_commands.dart';
import '../../engine/commands/booster_kind.dart';
import '../../engine/commands/revive_command.dart';
import '../../engine/level/level_source.dart';
import '../../engine/level/level_spec.dart';
import '../../engine/simulation/game_status.dart';
import '../../game/arena_cue.dart';
import '../../game/arena_game.dart';
import 'level_assets.dart';
import 'play_cubit.dart';
import 'play_state.dart';
import 'prototype_tuning.dart';
import 'widgets/booster_bar_widget.dart';
import 'widgets/hud_widget.dart';
import 'widgets/play_overlay_widget.dart';
import 'widgets/tuning_sheet_widget.dart';

/// The play screen (roadmap 5): HUD, the Flame arena, the booster bar and
/// the cards for unlocks, wins and jams. Levels follow the saved progress.
/// A long press on the progress bar opens the prototype's tuning sheet.
class PlayScreen extends StatefulWidget {
  const PlayScreen({
    super.key,
    required this.store,
    required this.ads,
    this.sound,
  });

  final GameStore store;
  final RewardedAds ads;

  /// Plays the sounds; `null` is silent.
  final GameSoundEngine? sound;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late final PlayCubit _cubit = PlayCubit(store: widget.store, ads: widget.ads);
  LevelSource? _source;
  ArenaGame? _game;
  LevelSpec? _spec;
  PrototypeTuning _tuning = const PrototypeTuning();
  late final SoundPlayer _sounds = SoundPlayer(
    isEnabled: () => _cubit.state.settings.sound,
    engine: widget.sound,
  );
  late final AppHaptics _haptics = AppHaptics(
    isEnabled: () => _cubit.state.settings.haptics,
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  Future<void> _load() async {
    _source = await const LevelAssets().load(rootBundle);
    await _cubit.load();
    await _openLevel(_cubit.state.levelNumber);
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
        _game = ArenaGame(spec: spec, config: _tuning.toConfig(), onCue: _onCue)
          ..revision.addListener(_onTick);
      } else {
        game.start(spec, _tuning.toConfig());
      }
      _game!.speed = _cubit.state.speed;
    });
  }

  /// Tells the cubit when the engine says the level is won or jammed.
  void _onTick() {
    final status = _game!.level.status;
    if (_cubit.state.phase != PlayPhase.playing) return;
    if (status == GameStatus.won) {
      _sounds.play(GameSound.win);
      _haptics.heavy();
      _cubit.won();
    }
    if (status == GameStatus.jammed) {
      _sounds.play(GameSound.jam);
      _haptics.heavy();
      _cubit.jammed();
    }
  }

  /// Sounds and vibrations of the arena.
  void _onCue(ArenaCue cue) {
    switch (cue) {
      case ArenaCue.tap:
        _sounds.play(GameSound.tap);
        _haptics.tap();
      case ArenaCue.refused:
        _sounds.play(GameSound.refused);
        _haptics.knock();
      case ArenaCue.board:
        _sounds.board();
      case ArenaCue.busFull:
        _sounds.play(GameSound.full);
        _haptics.tap();
    }
  }

  Future<void> _doubleCoins() async {
    if (await _cubit.doubleCoins()) _sounds.play(GameSound.coin);
  }

  void _restart() {
    _cubit.restart();
    _game?.start(_spec!, _tuning.toConfig());
  }

  Future<void> _next() async {
    await _cubit.nextLevel();
    await _openLevel(_cubit.state.levelNumber);
  }

  Future<void> _revive({required bool byAd}) async {
    final paid = byAd
        ? await _cubit.reviveWithAd()
        : await _cubit.reviveWithCoins();
    if (paid) const ReviveCommand().apply(_game!.level);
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
    _sounds.play(GameSound.booster);
    _game!.revision.value++;
  }

  void _tell(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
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
