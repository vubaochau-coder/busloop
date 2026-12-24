import 'package:flutter/material.dart';

import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// The player's coins on the shop's app bar.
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
        Text(
          '$coins',
          style: const TextStyle(
            color: Color(0xFFF6C531),
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
