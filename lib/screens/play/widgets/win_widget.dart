import 'package:flutter/material.dart';

import 'card_overlay_widget.dart';
import 'coin_label_widget.dart';

/// Shown when the level is won: coins earned, doubling by ad, next level.
class WinWidget extends StatelessWidget {
  const WinWidget({
    super.key,
    required this.coins,
    required this.canDouble,
    required this.onDouble,
    required this.onNext,
  });

  final int coins;
  final bool canDouble;
  final VoidCallback onDouble;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return CardOverlayWidget(
      children: [
        Text('Thắng!', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        const Text('Đã đưa hết khách đi.'),
        const SizedBox(height: 12),
        CoinLabelWidget(coins: coins, size: 24),
        const SizedBox(height: 16),
        if (canDouble) ...[
          OutlinedButton.icon(
            onPressed: onDouble,
            icon: const Icon(Icons.ondemand_video),
            label: const Text('Nhân đôi xu'),
          ),
          const SizedBox(height: 8),
        ],
        FilledButton(onPressed: onNext, child: const Text('Màn tiếp')),
      ],
    );
  }
}
