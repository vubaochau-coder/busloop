import 'package:flutter/material.dart';

import '../../../engine/commands/booster_kind.dart';
import '../booster_labels.dart';
import 'card_overlay_widget.dart';
import '../../../core/l10n_ext.dart';

/// Announces a booster unlocked by reaching this level, with its gift.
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
    return CardOverlayWidget(
      children: [
        Icon(kind.icon, size: 48),
        const SizedBox(height: 8),
        Text(
          l10n.unlockTitle(kind.titleIn(l10n)),
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(kind.helpIn(l10n), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(l10n.unlockGift(gift)),
        const SizedBox(height: 16),
        FilledButton(onPressed: onDone, child: Text(l10n.unlockPlay)),
      ],
    );
  }
}
