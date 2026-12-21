import 'package:flutter/material.dart';

import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// A coin icon and an amount.
class CoinLabelWidget extends StatelessWidget {
  const CoinLabelWidget({super.key, required this.coins, this.size = 16});

  final int coins;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PixelIconWidget(PixelIcon.coin, size: size),
        const SizedBox(width: 2),
        Text(
          '$coins',
          style: TextStyle(fontSize: size, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
