import 'package:flutter/rendering.dart';

import 'wordmark_pixels.dart';

/// Paints the pixel logo ([wordmarkRows]) as large as fits, each logo
/// pixel a sharp square snapped to whole device pixels so that no seams
/// show between them.
class HomeLogoPainter extends CustomPainter {
  const HomeLogoPainter({required this.pixelRatio});

  /// Device pixels per logical pixel.
  final double pixelRatio;

  /// Logo pixels across and down.
  static int get columns => wordmarkRows.first.length;
  static int get rows => wordmarkRows.length;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = (size.width / columns).clamp(0.0, size.height / rows);
    // Whole device pixels per logo pixel, at least one.
    final cell = ((fit * pixelRatio).floorToDouble() / pixelRatio).clamp(
      1 / pixelRatio,
      double.infinity,
    );
    final left = ((size.width - cell * columns) / 2 * pixelRatio).round();
    final top = ((size.height - cell * rows) / 2 * pixelRatio).round();
    final origin = Offset(left / pixelRatio, top / pixelRatio);
    final paint = Paint()..isAntiAlias = false;
    final lines = wordmarkRows;
    for (var y = 0; y < lines.length; y++) {
      final line = lines[y];
      for (var x = 0; x < line.length; x++) {
        final color = wordmarkColors[line[x]];
        if (color == null) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell, cell).shift(origin),
          paint..color = Color(color),
        );
      }
    }
  }

  @override
  bool shouldRepaint(HomeLogoPainter old) => old.pixelRatio != pixelRatio;
}
