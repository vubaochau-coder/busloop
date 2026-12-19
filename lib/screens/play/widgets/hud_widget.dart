import 'package:flutter/material.dart';

import '../../../game/arena_game.dart';

/// Top bar: level number, progress, 1x / 2x and restart (roadmap 5). The loop badge is
/// drawn in the arena, above the depot. A long press on the progress bar
/// opens the prototype's tuning sheet.
class HudWidget extends StatelessWidget {
  const HudWidget({
    super.key,
    required this.game,
    required this.levelNumber,
    required this.onRestart,
    required this.onTuning,
    required this.onSpeedChanged,
  });

  final ArenaGame game;
  final int levelNumber;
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
            Text(
              'Màn $levelNumber',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onLongPress: onTuning,
                child: _progress(context),
              ),
            ),
            const SizedBox(width: 12),
            TextButton(
              onPressed: () {
                game.speed = game.speed == 1 ? 2 : 1;
                onSpeedChanged();
              },
              child: Text('${game.speed}x'),
            ),
            IconButton(onPressed: onRestart, icon: const Icon(Icons.refresh)),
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
