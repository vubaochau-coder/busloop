import 'package:flutter/material.dart';

import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';

/// One line of what a shop product gives: a pixel [icon] and its [text].
class ShopPerkWidget extends StatelessWidget {
  const ShopPerkWidget({
    super.key,
    required this.text,
    this.icon = PixelIcon.check,
  });

  final String text;
  final PixelIcon icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelIconWidget(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
