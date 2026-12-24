import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_click.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// The gold "VIP" badge with a crown at the top left of the home screen,
/// next to the daily reward, once Premium is bought; tapping it shows the
/// Premium perks again.
class HomeVipBadgeWidget extends StatelessWidget {
  const HomeVipBadgeWidget({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const _gold = Color(0xFFF6C531);
  static const _shine = Color(0xFFFFF3B0);
  static const _ink = Color(0xFF3A2A00);

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: context.l10n.premiumTitle,
      child: GestureDetector(
        key: const ValueKey('home-vip'),
        behavior: HitTestBehavior.opaque,
        onTap: () {
          PixelClick.play();
          onPressed();
        },
        child: CustomPaint(
          painter: const PixelFramePainter(face: _gold, highlight: _shine),
          child: const Padding(
            padding: EdgeInsets.fromLTRB(8, 5, 10, 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PixelIconWidget(PixelIcon.crown, size: 24),
                SizedBox(width: 4),
                Text(
                  'VIP',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
