import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../engine/level/level_source.dart';
import '../../engine/level/level_spec.dart';
import '../../engine/simulation/game_status.dart';
import '../../game/arena_game.dart';
import 'level_assets.dart';
import 'prototype_tuning.dart';
import 'widgets/hud_widget.dart';
import 'widgets/result_widget.dart';
import 'widgets/tuning_sheet_widget.dart';

/// The only screen for now: HUD and the Flame arena, playing levels 1, 2, 3…
/// in order (roadmap 9). Progress is not saved yet (stage 5). A long press
/// on the progress bar opens the prototype's tuning sheet.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  LevelSource? _source;
  ArenaGame? _game;
  LevelSpec? _spec;
  int _levelNumber = 1;
  PrototypeTuning _tuning = const PrototypeTuning();

  @override
  void initState() {
    super.initState();
    _loadLevels();
  }

  Future<void> _loadLevels() async {
    final source = await const LevelAssets().load(rootBundle);
    _source = source;
    await _openLevel(1);
  }

  /// Builds level [levelNumber] off the UI thread (past the seed list the
  /// solver runs) and starts it.
  Future<void> _openLevel(int levelNumber) async {
    final source = _source!;
    final spec = await compute(source.specFor, levelNumber);
    if (!mounted) return;
    setState(() {
      _levelNumber = levelNumber;
      _spec = spec;
      final game = _game;
      if (game == null) {
        _game = ArenaGame(spec: spec, config: _tuning.toConfig());
      } else {
        game.start(spec, _tuning.toConfig());
      }
    });
  }

  void _restart() => _game?.start(_spec!, _tuning.toConfig());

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
            : _playing(context, game),
      ),
    );
  }

  Widget _playing(BuildContext context, ArenaGame game) {
    game.devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return Column(
      children: [
        HudWidget(
          game: game,
          levelNumber: _levelNumber,
          onRestart: _restart,
          onTuning: _openTuning,
          onSpeedChanged: () => setState(() {}),
        ),
        Expanded(
          child: Stack(
            children: [
              GameWidget(game: game),
              ValueListenableBuilder(
                valueListenable: game.revision,
                builder: (context, _, _) => switch (game.level.status) {
                  GameStatus.playing => const SizedBox.shrink(),
                  final status => ResultWidget(
                    won: status == GameStatus.won,
                    onRestart: _restart,
                    onNext: () => _openLevel(_levelNumber + 1),
                  ),
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
