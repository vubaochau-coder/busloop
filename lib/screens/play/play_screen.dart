import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../../engine/level/level_spec.dart';
import '../../engine/level/prototype_levels.dart';
import '../../engine/simulation/game_status.dart';
import '../../game/arena_game.dart';
import 'prototype_tuning.dart';
import 'widgets/hud_widget.dart';
import 'widgets/result_widget.dart';
import 'widgets/tuning_sheet_widget.dart';

/// The prototype's only screen: HUD and the Flame arena, with no
/// prototype-only controls in sight (roadmap stage 3). A long press on the
/// progress bar opens the tuning sheet.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  static const _passengersPerColor = 40;
  static const _laneCount = 4;

  int _seed = 1;
  PrototypeTuning _tuning = const PrototypeTuning();
  late final ArenaGame _game = ArenaGame(
    spec: _spec(),
    config: _tuning.toConfig(),
  );

  LevelSpec _spec() => const PrototypeLevels().build(
    passengersPerColor: _passengersPerColor,
    laneCount: _laneCount,
    seed: _seed,
  );

  void _restart() => _game.start(_spec(), _tuning.toConfig());

  void _newLevel() {
    _seed++;
    _restart();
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
          ],
        ),
      ),
    );
  }
}
