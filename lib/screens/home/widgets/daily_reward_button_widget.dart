import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_button_widget.dart';
import '../../../widgets/pixel_badge_dot_widget.dart';

/// The gift on the home screen, a raised pixel button like the shop's back
/// button, that opens the daily reward at any time, with a red dot while
/// today's prize is still to claim.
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
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PixelIconButtonWidget(
          key: const ValueKey('home-daily'),
          icon: PixelIcon.gift,
          tooltip: context.l10n.dailyTitle,
          onPressed: onPressed,
        ),
        if (ready)
          const Positioned(top: -4, right: -4, child: PixelBadgeDotWidget()),
      ],
    );
  }
}
