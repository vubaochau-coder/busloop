import 'package:flutter/material.dart';

import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_digits_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// The dark pixel box at the end of a booster button, like the coins on
/// the HUD: the boosters left (`x3`) or, with [coin], the price in coins,
/// in pixel digits so a `2` never reads as an `8`.
class BoosterChipWidget extends StatelessWidget {
  const BoosterChipWidget({super.key, required this.text, this.coin = false});

  final String text;
  final bool coin;

  static const _face = Color(0xFF3A4049);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const PixelFramePainter(face: _face, highlight: _face),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 5, 8, 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (coin) ...[
              const PixelIconWidget(PixelIcon.coin, size: 16),
              const SizedBox(width: 3),
            ],
            PixelDigitsWidget(
              text,
              color: coin ? const Color(0xFFF6C531) : const Color(0xFFFFFFFF),
            ),
          ],
        ),
      ),
    );
  }
}
