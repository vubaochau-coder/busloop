import 'package:flutter/widgets.dart';

import 'pixel_digits_painter.dart';

/// A short count or price (`x2`, `120`) in hand-drawn pixel digits, sharp
/// at small sizes where the pixel font blurs.
class PixelDigitsWidget extends StatelessWidget {
  const PixelDigitsWidget(
    this.text, {
    super.key,
    required this.color,
    this.cell = 2,
  });

  /// Digits and `x` only; other letters are skipped.
  final String text;
  final Color color;

  /// Logical size of one map pixel.
  final double cell;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      child: CustomPaint(
        size: PixelDigitsPainter.measure(text, cell),
        painter: PixelDigitsPainter(text: text, color: color, cell: cell),
      ),
    );
  }
}
