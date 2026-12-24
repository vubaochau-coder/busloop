import 'package:flutter/widgets.dart';

import 'pixel_palette.dart';

/// The small red square with a dark outline that says "something new
/// here" on a button (the daily reward, the shop).
class PixelBadgeDotWidget extends StatelessWidget {
  const PixelBadgeDotWidget({super.key, this.size = 12});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFE33C32),
        border: Border.all(color: PixelPalette.outline, width: 2),
      ),
    );
  }
}
