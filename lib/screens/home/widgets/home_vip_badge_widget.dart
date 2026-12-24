import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_click.dart';
import '../../../widgets/pixel_frame_painter.dart';
import 'home_vip_sparkle_painter.dart';

/// The gold "VIP" badge with two pixel sparkles at the top left of the
/// home screen (no crown: a 16-pixel icon breaks up at badge size),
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
          painter: const PixelFramePainter(
            face: _gold,
            highlight: _shine,
            depth: 1,
          ),
          foregroundPainter: const HomeVipSparklePainter(),
          child: const Padding(
            padding: EdgeInsets.fromLTRB(16, 6, 16, 9),
            child: Text(
              'VIP',
              style: TextStyle(
                color: _ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
