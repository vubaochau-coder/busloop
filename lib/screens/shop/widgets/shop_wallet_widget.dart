import 'package:flutter/material.dart';

import '../../../widgets/pixel_digits_widget.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// The player's coins on the shop's app bar, in the pixel digits of the
/// prices.
class ShopWalletWidget extends StatelessWidget {
  const ShopWalletWidget({super.key, required this.coins});

  final int coins;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PixelIconWidget(PixelIcon.coin, size: 24),
        const SizedBox(width: 6),
        PixelDigitsWidget('$coins', color: const Color(0xFFF6C531), cell: 2.5),
      ],
    );
  }
}
