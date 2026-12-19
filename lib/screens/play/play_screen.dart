import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../engine/level/level_spec.dart';
import '../../engine/level/prototype_levels.dart';
import '../../engine/simulation/game_status.dart';
import '../../game/arena_game.dart';
import 'level_preset.dart';
import 'prototype_tuning.dart';
import 'widgets/hud_widget.dart';
import 'widgets/preset_bar_widget.dart';
import 'widgets/result_widget.dart';
import 'widgets/tuning_sheet_widget.dart';

/// The prototype's only screen: HUD, the Flame arena and a bar to pick a
/// level size (roadmap stage 3).
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  LevelPreset _preset = LevelPreset.medium;
  int _seed = 1;
  PrototypeTuning _tuning = const PrototypeTuning();
  late final ArenaGame _game = ArenaGame(
    spec: _spec(),
    config: _tuning.toConfig(),
  );

  LevelSpec _spec() => const PrototypeLevels().build(
    passengersPerColor: _preset.perColor,
    laneCount: _preset.lanes,
    seed: _seed,
  );

  void _restart() => _game.start(_spec(), _tuning.toConfig());

  void _newLevel() {
    _seed++;
    _restart();
  }

  void _pickPreset(LevelPreset preset) {
    setState(() => _preset = preset);
    _newLevel();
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
    _game.devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFF9CC57A),
      body: SafeArea(
        child: Column(
          children: [
            HudWidget(
              game: _game,
              onRestart: _restart,
              onTuning: _openTuning,
              onSpeedChanged: () => setState(() {}),
            ),
            Expanded(
              child: Stack(
                children: [
                  GameWidget(game: _game),
                  ValueListenableBuilder(
                    valueListenable: _game.revision,
                    builder: (context, _, _) =>
                        _game.level.status == GameStatus.playing
                        ? const SizedBox.shrink()
                        : ResultWidget(
                            won: _game.level.status == GameStatus.won,
                            onRestart: _restart,
                            onNext: _newLevel,
                          ),
                  ),
                ],
              ),
            ),
            PresetBarWidget(
              selected: _preset,
              onSelected: _pickPreset,
              onNewLevel: _newLevel,
            ),
          ],
        ),
      ),
    );
  }
}
