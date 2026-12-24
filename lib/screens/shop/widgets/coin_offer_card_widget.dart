import 'package:flutter/material.dart';

import '../../../widgets/pixel_frame_painter.dart';
import '../../../widgets/pixel_palette.dart';

/// A coin shop offer: a pixel card with its name, blurb, a red "-N%" tag
/// when it saves coins, and one tile per booster kind side by side.
class CoinOfferCardWidget extends StatelessWidget {
  const CoinOfferCardWidget({
    super.key,
    required this.title,
    required this.detail,
    required this.discount,
    required this.tiles,
    this.featured = false,
  });

  final String title;
  final String detail;

  /// Percent saved; 0 shows no tag.
  final int discount;
  final List<Widget> tiles;

  /// A gold card, for the weekly deal.
  final bool featured;

  static const _gold = Color(0xFFFFE9A8);
  static const _goldHighlight = Color(0xFFFFF6D6);
  static const _tag = Color(0xFFE33C32);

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
              _heading(),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, tile) in tiles.indexed) ...[
                    if (i > 0) const SizedBox(width: 12),
                    Expanded(child: tile),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                detail,
                style: const TextStyle(color: PixelPalette.paperMuted),
              ),
            ],
          ),
        ),
        if (discount > 0) _discountTag(),
      ],
    );
  }

  Widget _discountTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _tag,
        border: Border.all(color: PixelPalette.outline, width: 2),
      ),
      child: Text(
        '-$discount%',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
