import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../engine/commands/booster_kind.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../booster_labels.dart';
import 'coin_label_widget.dart';

/// The boosters under the lot (roadmap 4.7), each in one row: icon, name,
/// then the count, the price when none is left, or the level that
/// unlocks it. The "!" on each button explains the boosters.
class BoosterBarWidget extends StatelessWidget {
  const BoosterBarWidget({
    super.key,
    required this.countOf,
    required this.unlockLevelOf,
    required this.price,
    required this.onUse,
    required this.onHelp,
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

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF6F9A52),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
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
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          FilledButton.tonal(
            key: ValueKey('booster-${kind.name}'),
            onPressed: lockedUntil == null ? () => onUse(kind) : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              children: [
                PixelIconWidget(
                  lockedUntil == null ? kind.icon : PixelIcon.lock,
                  size: 30,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    kind.titleIn(context.l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                _badge(context, kind, lockedUntil),
              ],
            ),
          ),
          Positioned(top: -6, right: -4, child: _help()),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, BoosterKind kind, int? lockedUntil) {
    if (lockedUntil != null) {
      return Text(
        context.l10n.hudLevel(lockedUntil),
        style: const TextStyle(fontSize: 12),
      );
    }
    final count = countOf(kind);
    if (count == 0) return CoinLabelWidget(coins: price, size: 13);
    return Text(
      'x$count',
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
    );
  }

  /// A small round "!" that explains the boosters.
  Widget _help() {
    return Material(
      color: const Color(0xFFF2C94C),
      shape: const CircleBorder(
        side: BorderSide(color: Color(0xFF1E2128), width: 2),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onHelp,
        child: const SizedBox(
          width: 22,
          height: 22,
          child: Center(
            child: Text(
              '!',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1E2128),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
