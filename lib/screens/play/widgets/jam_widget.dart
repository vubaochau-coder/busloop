import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../engine/rules/jam_cause.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'coin_label_widget.dart';
import 'sheet_overlay_widget.dart';

/// Shown when the station is jammed (roadmap 4.4, 4.6): revive with one
/// more bay (first by ad, then coins), use a booster below, or play again.
/// With every locked bay open only playing again is left. A jam of locked
/// buses (roadmap 4.12) cannot be revived: a bay would not clear it.
class JamWidget extends StatelessWidget {
  const JamWidget({
    super.key,
    required this.canRevive,
    this.cause,
    required this.bayCount,
    required this.adAvailable,
    required this.revivePrice,
    required this.coins,
    required this.onReviveAd,
    required this.onReviveCoins,
    required this.onRestart,
  });

  /// False when the station already has the most bays.
  final bool canRevive;

  /// Why the level is jammed; a full station when null.
  final JamCause? cause;

  /// Bays of the station now.
  final int bayCount;
  final bool adAvailable;
  final int revivePrice;
  final int coins;
  final VoidCallback onReviveAd;
  final VoidCallback onReviveCoins;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SheetOverlayWidget(
      title: l10n.jamTitle,
      titleColor: const Color(0xFFC62828),
      children: [
        Text(switch (cause) {
          JamCause.locked => l10n.jamLockedBody,
          JamCause.barred => l10n.jamBarredBody,
          JamCause.stationFull || null => l10n.jamBody,
        }),
        const SizedBox(height: 16),
        if (canRevive)
          _revive(context)
        else if ((cause ?? JamCause.stationFull) == JamCause.stationFull)
          Text(l10n.jamStationMax(bayCount)),
        const SizedBox(height: 6),
        Text(
          l10n.jamOrUseBooster,
          style: const TextStyle(fontSize: 12, color: PixelPalette.paperMuted),
        ),
        const SizedBox(height: 4),
        PixelButtonWidget(
          key: const ValueKey('jam-restart'),
          label: l10n.jamRestart,
          variant: canRevive
              ? PixelButtonVariant.link
              : PixelButtonVariant.primary,
          onPressed: onRestart,
        ),
      ],
    );
  }

  Widget _revive(BuildContext context) {
    final l10n = context.l10n;
    if (adAvailable) {
      return PixelButtonWidget(
        key: const ValueKey('jam-revive'),
        label: l10n.jamRevive,
        icon: const PixelIconWidget(PixelIcon.ad),
        onPressed: onReviveAd,
      );
    }
    return PixelButtonWidget(
      key: const ValueKey('jam-revive'),
      label: l10n.jamRevive,
      trailing: CoinLabelWidget(coins: revivePrice, size: 17),
      onPressed: coins >= revivePrice ? onReviveCoins : null,
    );
  }
}
