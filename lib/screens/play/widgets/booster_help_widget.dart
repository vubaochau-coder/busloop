import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../engine/commands/booster_kind.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../../widgets/pixel_sheet_widget.dart';
import '../booster_labels.dart';

/// What each booster does, opened from the "!" on the booster bar
/// (roadmap 4.7).
class BoosterHelpWidget extends StatelessWidget {
  const BoosterHelpWidget({super.key, required this.unlockLevelOf});

  /// The level that unlocks a kind, or `null` when it is unlocked.
  final int? Function(BoosterKind kind) unlockLevelOf;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PixelSheetWidget(
      title: l10n.boosterHelpTitle,
      children: [
        for (final kind in BoosterKind.values) _row(context, kind),
        const SizedBox(height: 8),
        PixelButtonWidget(
          label: l10n.boosterHelpOk,
          onPressed: () => Navigator.maybePop(context),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, BoosterKind kind) {
    final l10n = context.l10n;
    final locked = unlockLevelOf(kind);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelIconWidget(kind.icon, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kind.titleIn(l10n),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(kind.helpIn(l10n), textAlign: TextAlign.start),
                if (locked != null)
                  Text(
                    l10n.hudLevel(locked),
                    style: const TextStyle(color: PixelPalette.paperMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
