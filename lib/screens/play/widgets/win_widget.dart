import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import 'coin_label_widget.dart';
import 'sheet_overlay_widget.dart';

/// Shown when the level is won: coins earned; double them by ad or go on
/// to the next level, side by side; or go home, a quiet link below. After
/// a daily [challenge] the way on is back to the calendar instead.
class WinWidget extends StatelessWidget {
  const WinWidget({
    super.key,
    required this.coins,
    required this.canDouble,
    required this.onDouble,
    required this.onNext,
    required this.onHome,
    this.challenge = false,
    this.coinKey,
  });

  final int coins;
  final bool canDouble;
  final VoidCallback onDouble;
  final VoidCallback onNext;
  final VoidCallback onHome;
  final bool challenge;

  /// On the coin amount, where the won coins fly from.
  final Key? coinKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SheetOverlayWidget(
      title: l10n.winTitle,
      titleColor: const Color(0xFF2E7D32),
      children: [
        Text(l10n.winSubtitle),
        const SizedBox(height: 8),
        Center(
          child: Visibility.maintain(
            visible: !challenge || coins > 0,
            child: CoinLabelWidget(key: coinKey, coins: coins, size: 26),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            if (canDouble) ...[
              Expanded(
                child: PixelButtonWidget(
                  key: const ValueKey('win-double'),
                  label: l10n.winDoubleCoins,
                  icon: const PixelIconWidget(PixelIcon.ad),
                  variant: PixelButtonVariant.secondary,
                  onPressed: onDouble,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(child: challenge ? _calendar(context) : _next(context)),
          ],
        ),
        if (!challenge) ...[
          const SizedBox(height: 4),
          PixelButtonWidget(
            key: const ValueKey('win-home'),
            label: l10n.hudHome,
            variant: PixelButtonVariant.link,
            onPressed: onHome,
          ),
        ] else
          const SizedBox(height: 12),
      ],
    );
  }

  Widget _next(BuildContext context) => PixelButtonWidget(
    key: const ValueKey('win-next'),
    label: context.l10n.winNext,
    icon: const Icon(Icons.play_arrow_rounded),
    onPressed: onNext,
  );

  Widget _calendar(BuildContext context) => PixelButtonWidget(
    key: const ValueKey('win-calendar'),
    label: context.l10n.challengeBack,
    icon: const PixelIconWidget(PixelIcon.calendar),
    onPressed: onHome,
  );
}
