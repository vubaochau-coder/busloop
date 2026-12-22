import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../engine/commands/booster_kind.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../booster_labels.dart';
import 'booster_button_widget.dart';
import 'booster_chip_widget.dart';

/// The boosters under the lot (roadmap 4.7), each a pixel button in one
/// row: icon, name, then the count, the price when none is left, or the
/// level that unlocks it. The "!" on each button explains the boosters;
/// the booster [picking] a bus turns gold and a tap on it cancels.
class BoosterBarWidget extends StatelessWidget {
  const BoosterBarWidget({
    super.key,
    required this.countOf,
    required this.unlockLevelOf,
    required this.price,
    required this.onUse,
    required this.onHelp,
    this.picking,
  });

  /// Boosters owned of a kind.
  final int Function(BoosterKind kind) countOf;

  /// The level that unlocks a kind, or `null` when it is unlocked.
  final int? Function(BoosterKind kind) unlockLevelOf;

  /// Coins for one booster when none is left.
  final int price;

  final void Function(BoosterKind kind) onUse;

  /// Shows what the boosters do.
  final VoidCallback onHelp;

  /// The booster waiting for the player to pick a bus, if any.
  final BoosterKind? picking;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF6F9A52),
      padding: const EdgeInsets.fromLTRB(8, 14, 12, 8),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: BoosterButtonWidget(
        key: ValueKey('booster-${kind.name}'),
        icon: kind.icon,
        label: kind.titleIn(context.l10n),
        active: picking == kind,
        onPressed: lockedUntil == null ? () => onUse(kind) : null,
        onHelp: onHelp,
        badge: _badge(context, kind, lockedUntil),
      ),
    );
  }

  Widget _badge(BuildContext context, BoosterKind kind, int? lockedUntil) {
    final l10n = context.l10n;
    if (lockedUntil != null) {
      return Text(
        l10n.hudLevel(lockedUntil),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF5C6370),
        ),
      );
    }
    if (picking == kind) {
      return Text(
        l10n.cancel,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: PixelButtonVariant.primary.ink,
        ),
      );
    }
    final count = countOf(kind);
    if (count == 0) return BoosterChipWidget(text: '$price', coin: true);
    return BoosterChipWidget(text: 'x$count');
  }
}
