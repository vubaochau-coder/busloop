import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_click.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';

/// The gift on the home screen that opens the daily reward at any time,
/// with a red dot while today's prize is still to claim.
class DailyRewardButtonWidget extends StatelessWidget {
  const DailyRewardButtonWidget({
    super.key,
    required this.ready,
    required this.onPressed,
  });

  /// Today's prize is still to claim.
  final bool ready;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.dailyTitle,
      child: GestureDetector(
        key: const ValueKey('home-daily'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          PixelClick.play();
          onPressed();
        },
        child: SizedBox.square(
          dimension: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const PixelIconWidget(PixelIcon.gift, size: 32),
              if (ready)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE33C32),
                      border: Border.all(color: PixelPalette.outline, width: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
