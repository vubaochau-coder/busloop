import 'package:flutter/material.dart';

import '../../../core/title_font.dart';
import 'card_overlay_widget.dart';
import 'coin_label_widget.dart';
import '../../../core/l10n_ext.dart';
import '../../../engine/model/station.dart';

/// Shown when the station is jammed (roadmap 4.4, 4.6): revive with one
/// more bay (first by ad, then coins), use a booster below, or play again.
/// At seven bays only playing again is left.
class JamWidget extends StatelessWidget {
  const JamWidget({
    super.key,
    required this.canRevive,
    required this.adAvailable,
    required this.revivePrice,
    required this.coins,
    required this.onReviveAd,
    required this.onReviveCoins,
    required this.onRestart,
  });

  /// False when the station already has the most bays.
  final bool canRevive;
  final bool adAvailable;
  final int revivePrice;
  final int coins;
  final VoidCallback onReviveAd;
  final VoidCallback onReviveCoins;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CardOverlayWidget(
      children: [
        Text(
          l10n.jamTitle,
          style: TitleFont.of(
            context,
            size: 48,
            color: const Color(0xFFC62828),
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.jamBody, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        if (!canRevive)
          Text(l10n.jamStationMax(Station.maxBays))
        else if (adAvailable)
          FilledButton.icon(
            onPressed: onReviveAd,
            icon: const Icon(Icons.ondemand_video),
            label: Text(l10n.jamRevive),
          )
        else
          FilledButton(
            onPressed: coins >= revivePrice ? onReviveCoins : null,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text('${l10n.jamRevive}  ')),
                CoinLabelWidget(coins: revivePrice),
              ],
            ),
          ),
        const SizedBox(height: 4),
        Text(l10n.jamOrUseBooster, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 8),
        TextButton(onPressed: onRestart, child: Text(l10n.jamRestart)),
      ],
    );
  }
}
