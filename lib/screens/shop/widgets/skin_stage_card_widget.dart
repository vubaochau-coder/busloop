import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../economy/shop_skin.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'skin_stage_widget.dart';

/// The top of a skin tab (roadmap 10): [skin] on the stage, its name and
/// one button: "In use", "Use" for a skin owned, else its price in coins.
class SkinStageCardWidget extends StatelessWidget {
  const SkinStageCardWidget({
    super.key,
    required this.skin,
    required this.title,
    required this.price,
    required this.owned,
    required this.worn,
    required this.onBuy,
    required this.onWear,
    this.effects = true,
  });

  final ShopSkin skin;
  final String title;
  final int price;
  final bool owned;
  final bool worn;
  final VoidCallback onBuy;
  final VoidCallback onWear;

  /// Whether buses show their driving effects (a setting).
  final bool effects;

  static const double stageHeight = 196;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const PixelFramePainter(
        face: PixelPalette.paper,
        highlight: Color(0xFFFFFFFF),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PixelPalette.unit),
        child: Column(
          children: [
            SizedBox(
              height: stageHeight,
              child: SkinStageWidget(skin: skin, effects: effects),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: PixelPalette.paperInk,
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(width: 136, child: _button(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _button(BuildContext context) {
    final l10n = context.l10n;
    if (owned) {
      return PixelButtonWidget(
        label: worn ? l10n.shopSkinWorn : l10n.shopSkinWear,
        height: 48,
        fontSize: 16,
        variant: PixelButtonVariant.secondary,
        onPressed: worn ? null : onWear,
      );
    }
    return PixelButtonWidget(
      label: '$price',
      height: 48,
      icon: const PixelIconWidget(PixelIcon.coin, size: 20),
      onPressed: onBuy,
    );
  }
}
