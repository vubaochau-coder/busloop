import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../economy/bus_skin.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'skin_preview_painter.dart';

/// One bus skin of the shop (roadmap 10): three buses of the skin on top,
/// its name and a button under them. The button says "In use" on a gold
/// card for the skin buses are drawn with, "Use" for a skin owned, else
/// its price in coins.
class SkinCardWidget extends StatelessWidget {
  const SkinCardWidget({
    super.key,
    required this.skin,
    required this.title,
    required this.price,
    required this.owned,
    required this.worn,
    required this.onBuy,
    required this.onWear,
  });

  final BusSkin skin;
  final String title;
  final int price;
  final bool owned;
  final bool worn;
  final VoidCallback onBuy;
  final VoidCallback onWear;

  static const _gold = Color(0xFFFFE9A8);
  static const _goldHighlight = Color(0xFFFFF6D6);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PixelFramePainter(
        face: worn ? _gold : PixelPalette.paper,
        highlight: worn ? _goldHighlight : const Color(0xFFFFFFFF),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Column(
          children: [
            SizedBox(
              height: 140,
              width: double.infinity,
              child: CustomPaint(painter: SkinPreviewPainter(skin)),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PixelPalette.paperInk,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            _button(context),
          ],
        ),
      ),
    );
  }

  Widget _button(BuildContext context) {
    final l10n = context.l10n;
    if (worn) {
      return PixelButtonWidget(
        label: l10n.shopSkinWorn,
        height: 44,
        fontSize: 15,
        onPressed: null,
      );
    }
    if (owned) {
      return PixelButtonWidget(
        label: l10n.shopSkinWear,
        height: 44,
        fontSize: 15,
        variant: PixelButtonVariant.secondary,
        onPressed: onWear,
      );
    }
    return PixelButtonWidget(
      label: '',
      height: 44,
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PixelIconWidget(PixelIcon.coin, size: 18),
          const SizedBox(width: 6),
          Text('$price'),
        ],
      ),
      onPressed: onBuy,
    );
  }
}
