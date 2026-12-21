import 'package:flutter/material.dart';

import '../../../core/title_font.dart';
import 'card_overlay_widget.dart';
import 'coin_label_widget.dart';
import '../../../core/l10n_ext.dart';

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
        Text(
          context.l10n.winTitle,
          style: TitleFont.of(
            context,
            size: 48,
            color: const Color(0xFF2E7D32),
          ),
        ),
        const SizedBox(height: 8),
        Text(context.l10n.winSubtitle),
        const SizedBox(height: 12),
        CoinLabelWidget(coins: coins, size: 24),
        const SizedBox(height: 16),
        if (canDouble) ...[
          OutlinedButton.icon(
            onPressed: onDouble,
            icon: const Icon(Icons.ondemand_video),
            label: Text(context.l10n.winDoubleCoins),
          ),
          const SizedBox(height: 8),
        ],
        FilledButton(onPressed: onNext, child: Text(context.l10n.winNext)),
      ],
    );
  }
}
