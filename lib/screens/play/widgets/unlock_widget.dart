import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../engine/commands/booster_kind.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../booster_labels.dart';
import 'sheet_overlay_widget.dart';

/// Announces a booster unlocked by reaching this level, with its gift,
/// and that a long press on its button shows this help again.
class UnlockWidget extends StatelessWidget {
  const UnlockWidget({
    super.key,
    required this.kind,
    required this.gift,
    required this.onDone,
  });

  final BoosterKind kind;
  final int gift;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SheetOverlayWidget(
      leading: PixelIconWidget(kind.icon, size: 48),
      title: l10n.unlockTitle(kind.titleIn(l10n)),
      children: [
        Text(kind.helpIn(l10n)),
        const SizedBox(height: 8),
        Text(l10n.unlockHoldHint, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 8),
        Text(
          l10n.unlockGift(gift),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        PixelButtonWidget(label: l10n.unlockPlay, onPressed: onDone),
      ],
    );
  }
}
