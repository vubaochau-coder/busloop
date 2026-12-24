import 'package:flutter/material.dart';

import '../../../core/l10n_ext.dart';
import '../../../widgets/pixel_button_widget.dart';
import '../../../widgets/pixel_digits_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';

/// One booster kind of a coin shop offer: its icon and count (`x3`), its
/// name, and a button with the price in coins. A weekly deal already
/// bought shows the days left on a grey button instead.
class CoinOfferTileWidget extends StatelessWidget {
  const CoinOfferTileWidget({
    super.key,
    required this.icon,
    required this.name,
    required this.count,
    required this.price,
    required this.onBuy,
    this.waitDays = 0,
  });

  final PixelIcon icon;
  final String name;
  final int count;
  final int price;
  final VoidCallback onBuy;

  /// Days until a weekly deal can be bought again; 0 when it can be now.
  final int waitDays;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PixelIconWidget(icon, size: 40, semanticLabel: name),
            const SizedBox(width: 4),
            PixelDigitsWidget('x$count', color: PixelPalette.paperInk, cell: 3),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        _button(context),
      ],
    );
  }

  Widget _button(BuildContext context) {
    if (waitDays > 0) {
      return PixelButtonWidget(
        label: context.l10n.shopWeeklyWait(waitDays),
        height: 44,
        fontSize: 14,
        onPressed: null,
      );
    }
    return PixelButtonWidget(
      icon: const PixelIconWidget(PixelIcon.coin, size: 24),
      label: '$price',
      height: 44,
      fontSize: 18,
      onPressed: onBuy,
    );
  }
}
