import 'package:flutter/material.dart';

import 'card_overlay_widget.dart';
import 'coin_label_widget.dart';

/// Shown when the loop is jammed (roadmap 4.6): revive (first by ad, then
/// coins), use a booster below, or play again.
class JamWidget extends StatelessWidget {
  const JamWidget({
    super.key,
    required this.adAvailable,
    required this.revivePrice,
    required this.coins,
    required this.onReviveAd,
    required this.onReviveCoins,
    required this.onRestart,
  });

  final bool adAvailable;
  final int revivePrice;
  final int coins;
  final VoidCallback onReviveAd;
  final VoidCallback onReviveCoins;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    return CardOverlayWidget(
      children: [
        Text('Kẹt xe!', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text(
          'Vòng đầy và không xe nào đón được khách ở lề.\n'
          'Hồi sinh sẽ chở hết khách sát lề đi.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        if (adAvailable)
          FilledButton.icon(
            onPressed: onReviveAd,
            icon: const Icon(Icons.ondemand_video),
            label: const Text('Hồi sinh'),
          )
        else
          FilledButton(
            onPressed: coins >= revivePrice ? onReviveCoins : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Hồi sinh  '),
                CoinLabelWidget(coins: revivePrice),
              ],
            ),
          ),
        const SizedBox(height: 4),
        const Text(
          'hoặc dùng booster bên dưới',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 8),
        TextButton(onPressed: onRestart, child: const Text('Chơi lại')),
      ],
    );
  }
}
