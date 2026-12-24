import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_button_variant.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_digits_widget.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';

/// One item of the coin shop: a pixel card with the item's icon and name
/// on the left and a button with its price in coins on the right; a red
/// "-N%" tag on the top right corner when it saves coins. An item bought
/// up (the weekly pack this week) says "Owned" on a grey button.
class CoinItemRowWidget extends StatelessWidget {
  const CoinItemRowWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.price,
    required this.onBuy,
    this.contents,
    this.discount = 0,
    this.owned = false,
    this.featured = false,
  });

  final PixelIcon icon;
  final String title;

  /// A second line under the title (what a pack holds).
  final String? contents;
  final int price;
  final VoidCallback onBuy;

  /// Percent saved; 0 shows no tag.
  final int discount;
  final bool owned;

  /// A gold card, for the weekly pack.
  final bool featured;

  static const _gold = Color(0xFFFFE9A8);
  static const _goldHighlight = Color(0xFFFFF6D6);

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CustomPaint(
          painter: PixelFramePainter(
            face: featured ? _gold : PixelPalette.paper,
            highlight: featured ? _goldHighlight : const Color(0xFFFFFFFF),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 14),
            child: Row(
              children: [
                PixelIconWidget(icon, size: 40),
                const SizedBox(width: 12),
                Expanded(child: _name()),
                const SizedBox(width: 10),
                SizedBox(width: 112, child: _button(context)),
              ],
            ),
          ),
        ),
        if (discount > 0)
          Positioned(top: -8, right: -6, child: _tag('-$discount%')),
      ],
    );
  }

  Widget _name() {
    final contents = this.contents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: PixelPalette.paperInk,
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (contents != null)
          Text(
            contents,
            style: const TextStyle(color: PixelPalette.paperMuted),
          ),
      ],
    );
  }

  Widget _button(BuildContext context) {
    if (owned) {
      return PixelButtonWidget(
        label: context.l10n.shopOwned,
        height: 44,
        fontSize: 15,
        onPressed: null,
      );
    }
    return PixelButtonWidget(
      label: '',
      height: 44,
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PixelIconWidget(PixelIcon.coin, size: 20),
          const SizedBox(width: 6),
          PixelDigitsWidget(
            '$price',
            color: PixelButtonVariant.primary.ink,
            cell: 2.5,
          ),
        ],
      ),
      onPressed: onBuy,
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFE33C32),
        border: Border.all(color: PixelPalette.outline, width: 2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
