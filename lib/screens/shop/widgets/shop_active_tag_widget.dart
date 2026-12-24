import 'package:flutter/material.dart';

import '../../../widgets/pixel_palette.dart';

/// A small green tag with a dark outline, next to the name of a product
/// the player already owns ("Active").
class ShopActiveTagWidget extends StatelessWidget {
  const ShopActiveTagWidget({super.key, required this.text});

  final String text;

  static const _green = Color(0xFF3FA34D);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _green,
        border: Border.all(color: PixelPalette.outline, width: 2),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
