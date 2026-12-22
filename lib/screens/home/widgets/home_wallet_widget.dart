import 'package:flutter/material.dart';

import '../../../widgets/pixel_palette.dart';
import '../../play/widgets/coin_label_widget.dart';

/// The player's coins at the top right of the home screen, on a dark
/// plate so they read over the sky.
class HomeWalletWidget extends StatelessWidget {
  const HomeWalletWidget({super.key, required this.coins});

  final int coins;

  static const _ink = Color(0xFFF4EFE2);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PixelPalette.outline.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: _ink),
          child: CoinLabelWidget(coins: coins, size: 20),
        ),
      ),
    );
  }
}
