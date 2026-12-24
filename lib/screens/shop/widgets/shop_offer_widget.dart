import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../premium/shop_offer_status.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import 'shop_active_tag_widget.dart';

/// One product of the shop screen: a pixel card with its icon, name,
/// blurb, what is inside ([contents]) and a full-width buy button. The
/// button says why it cannot be pressed: "…" while asking the store and
/// "Coming soon" without a price. An owned product has no button and an
/// "Active" tag next to its name instead.
class ShopOfferWidget extends StatelessWidget {
  const ShopOfferWidget({
    super.key,
    required this.icon,
    required this.title,
    this.detail,
    required this.contents,
    required this.status,
    required this.price,
    required this.onBuy,
    this.featured = false,
  });

  final PixelIcon icon;
  final String title;
  final String? detail;
  final Widget contents;
  final ShopOfferStatus status;
  final String? price;
  final VoidCallback onBuy;

  /// A gold card, for the product the shop puts first.
  final bool featured;

  static const _gold = Color(0xFFFFE9A8);
  static const _goldHighlight = Color(0xFFFFF6D6);
  static const _goldInk = Color(0xFF8A5A00);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: PixelFramePainter(
        face: featured ? _gold : PixelPalette.paper,
        highlight: featured ? _goldHighlight : const Color(0xFFFFFFFF),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: PixelPalette.paperInk),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _heading(context),
              const SizedBox(height: 10),
              contents,
              if (status != ShopOfferStatus.owned) ...[
                const SizedBox(height: 14),
                _action(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context) {
    return Row(
      children: [
        PixelIconWidget(icon, size: featured ? 48 : 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: featured ? 22 : 18,
                      fontWeight: FontWeight.w900,
                      color: featured ? _goldInk : PixelPalette.paperInk,
                    ),
                  ),
                  if (status == ShopOfferStatus.owned)
                    ShopActiveTagWidget(text: context.l10n.shopActive),
                ],
              ),
              if (detail case final detail?)
                Text(
                  detail,
                  style: const TextStyle(color: PixelPalette.paperMuted),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _action(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (status) {
      ShopOfferStatus.forSale || ShopOfferStatus.buying => price ?? '…',
      ShopOfferStatus.checking => '…',
      _ => l10n.shopComingSoon,
    };
    return PixelButtonWidget(
      label: label,
      onPressed: status == ShopOfferStatus.forSale ? onBuy : null,
    );
  }
}
