import 'package:flutter/material.dart';

import '../../../game/arena_game.dart';
import 'loop_badge_widget.dart';

/// Top bar: progress, loop places in use, 1x / 2x, restart and tuning
/// (roadmap 5).
class HudWidget extends StatelessWidget {
  const HudWidget({
    super.key,
    required this.game,
    required this.onRestart,
    required this.onTuning,
    required this.onSpeedChanged,
  });

  final ArenaGame game;
  final VoidCallback onRestart;
  final VoidCallback onTuning;
  final VoidCallback onSpeedChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
      child: ValueListenableBuilder(
        valueListenable: game.revision,
        builder: (context, _, _) => Row(
          children: [
            Expanded(child: _progress(context)),
            const SizedBox(width: 12),
            LoopBadgeWidget(level: game.level),
            TextButton(
              onPressed: () {
                game.speed = game.speed == 1 ? 2 : 1;
                onSpeedChanged();
              },
              child: Text('${game.speed}x'),
            ),
            IconButton(onPressed: onRestart, icon: const Icon(Icons.refresh)),
            IconButton(onPressed: onTuning, icon: const Icon(Icons.tune)),
          ],
        ),
      ),
    );
  }

  Widget _progress(BuildContext context) {
    final total = game.totalPassengers;
    final boarded = total - game.level.remainingPassengers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: total == 0 ? 0 : boarded / total,
          minHeight: 10,
          borderRadius: BorderRadius.circular(5),
        ),
        const SizedBox(height: 2),
        Text('$boarded / $total', style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
