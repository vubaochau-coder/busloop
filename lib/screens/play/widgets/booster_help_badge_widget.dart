import 'package:flutter/material.dart';

import '../../../core/title_font.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_palette.dart';

/// The small gold "i" square on the corner of a booster button: opens
/// what the boosters do.
class BoosterHelpBadgeWidget extends StatelessWidget {
  const BoosterHelpBadgeWidget({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final variant = PixelButtonVariant.primary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // A wider area than the drawn square, easier to hit.
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: CustomPaint(
          painter: PixelFramePainter(
            face: variant.face,
            highlight: variant.highlight,
            depth: 1,
          ),
          child: const SizedBox(
            width: 27,
            height: 27 + PixelPalette.unit,
            child: Padding(
              padding: EdgeInsets.only(bottom: PixelPalette.unit),
              child: Center(
                child: Text(
                  'i',
                  style: TextStyle(
                    fontFamily: TitleFont.family,
                    fontSize: 18,
                    color: PixelPalette.outline,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
