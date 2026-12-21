import 'package:flutter/material.dart';

import '../../../engine/commands/booster_kind.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../booster_labels.dart';
import 'coin_label_widget.dart';
import '../../../core/l10n_ext.dart';

/// The three boosters under the depot (roadmap 5): count, or price when
/// none is left, or the level that unlocks it.
class BoosterBarWidget extends StatelessWidget {
  const BoosterBarWidget({
    super.key,
    required this.countOf,
    required this.unlockLevelOf,
    required this.price,
    required this.onUse,
  });

  /// Boosters owned of a kind.
  final int Function(BoosterKind kind) countOf;

  /// The level that unlocks a kind, or `null` when it is unlocked.
  final int? Function(BoosterKind kind) unlockLevelOf;

  /// Coins for one booster when none is left.
  final int price;

  final void Function(BoosterKind kind) onUse;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF6F9A52),
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
      child: Row(
        children: [
          for (final kind in BoosterKind.values)
            Expanded(child: _button(context, kind)),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, BoosterKind kind) {
    final lockedUntil = unlockLevelOf(kind);
    final count = countOf(kind);
    final l10n = context.l10n;
    final Widget badge = lockedUntil != null
        ? Text(l10n.hudLevel(lockedUntil), style: const TextStyle(fontSize: 12))
        : count > 0
        ? Text('x$count', style: const TextStyle(fontWeight: FontWeight.w800))
        : CoinLabelWidget(coins: price, size: 13);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Tooltip(
        message: kind.helpIn(l10n),
        child: FilledButton.tonal(
          onPressed: lockedUntil == null ? () => onUse(kind) : null,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelIconWidget(
                lockedUntil == null ? kind.icon : PixelIcon.lock,
                size: 24,
              ),
              Text(kind.titleIn(l10n), style: const TextStyle(fontSize: 12)),
              badge,
            ],
          ),
        ),
      ),
    );
  }
}
