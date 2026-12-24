import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'challenge_star_widget.dart';

/// Under the calendar: the hint about the gold cup and what a star, a
/// number and a lock mean (roadmap 9).
class ChallengeLegendWidget extends StatelessWidget {
  const ChallengeLegendWidget({super.key});

  static const _muted = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: PixelPalette.paperMuted,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          color: const Color(0xFFE9E1CC),
          child: Row(
            children: [
              const PixelIconWidget(PixelIcon.trophyGold, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.challengeHint,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PixelPalette.paperInk,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 4,
          children: [
            _item(
              const ChallengeStarWidget(size: 16),
              l10n.challengeLegendDone,
            ),
            _item(_box(), l10n.challengeLegendMissed),
            _item(
              const PixelIconWidget(PixelIcon.lock, size: 16),
              l10n.challengeLegendLocked,
            ),
          ],
        ),
      ],
    );
  }

  Widget _box() => Container(
    width: 14,
    height: 14,
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: PixelPalette.outline, width: 2),
    ),
  );

  Widget _item(Widget icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 4),
      Text(label, style: _muted),
    ],
  );
}
