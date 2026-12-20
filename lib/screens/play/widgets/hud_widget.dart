import 'package:flutter/material.dart';

import '../../../game/arena_game.dart';
import 'coin_label_widget.dart';

/// Top bar: level number, progress, coins, 1x / 2x, sound and restart
/// (roadmap 5).
/// The loop badge is drawn in the arena, above the depot. A long press on
/// the progress bar opens the prototype's tuning sheet.
class HudWidget extends StatelessWidget {
  const HudWidget({
    super.key,
    required this.game,
    required this.levelNumber,
    required this.coins,
    required this.speed,
    required this.sound,
    required this.onSoundToggle,
    required this.onShop,
    required this.onRestart,
    required this.onTuning,
    required this.onSpeedToggle,
  });

  final ArenaGame game;
  final int levelNumber;
  final int coins;
  final int speed;
  final bool sound;
  final VoidCallback onSoundToggle;

  /// Tapping the coins opens the shop.
  final VoidCallback onShop;
  final VoidCallback onRestart;
  final VoidCallback onTuning;
  final VoidCallback onSpeedToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 4),
      child: Row(
        children: [
          Text(
            'Màn $levelNumber',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onLongPress: onTuning,
              child: ValueListenableBuilder(
                valueListenable: game.revision,
                builder: (context, _, _) => _progress(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: onShop,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: CoinLabelWidget(coins: coins),
            ),
          ),
          TextButton(onPressed: onSpeedToggle, child: Text('${speed}x')),
          IconButton(
            onPressed: onSoundToggle,
            visualDensity: VisualDensity.compact,
            tooltip: sound ? 'Tắt âm thanh' : 'Bật âm thanh',
            icon: Icon(sound ? Icons.volume_up : Icons.volume_off),
          ),
          IconButton(
            onPressed: onRestart,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.refresh),
          ),
        ],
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
