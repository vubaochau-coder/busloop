import 'package:flutter/rendering.dart';

import 'pixel_digit_pixels.dart';

/// Paints [text] (digits and `x`) with the maps of [pixelDigitRows], each
/// map pixel a [cell] square snapped to whole logical pixels. In the
/// digits every lit pixel also lights the one to its right, a bold stroke
/// that reads like the pixel icons; one empty column parts the letters.
class PixelDigitsPainter extends CustomPainter {
  const PixelDigitsPainter({
    required this.text,
    required this.color,
    required this.cell,
  });

  final String text;
  final Color color;
  final double cell;

  /// Columns [letter] takes, bold stroke and gap included; 0 when it has
  /// no map.
  static int _advance(String letter) {
    final rows = pixelDigitRows[letter];
    if (rows == null) return 0;
    return rows.first.length + (pixelThinLetters.contains(letter) ? 1 : 2);
  }

  /// Logical size of [text] drawn with [cell] squares.
  static Size measure(String text, double cell) {
    var columns = 0;
    for (var i = 0; i < text.length; i++) {
      columns += _advance(text[i]);
    }
    if (columns > 0) columns--;
    return Size(columns * cell, pixelDigitHeight * cell);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..isAntiAlias = false
      ..color = color;
    var column = 0;
    for (var i = 0; i < text.length; i++) {
      final rows = pixelDigitRows[text[i]];
      if (rows != null) {
        final stroke = pixelThinLetters.contains(text[i]) ? 1 : 2;
        _letter(canvas, paint, rows, column * cell, stroke);
      }
      column += _advance(text[i]);
    }
  }

  void _letter(
    Canvas canvas,
    Paint paint,
    List<String> rows,
    double left,
    int stroke,
  ) {
    double edge(double origin, int i) => (origin + i * cell).roundToDouble();
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        if (rows[y][x] != '#') continue;
        canvas.drawRect(
          Rect.fromLTRB(
            edge(left, x),
            edge(0, y),
            edge(left, x + stroke),
            edge(0, y + 1),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PixelDigitsPainter old) =>
      old.text != text || old.color != color || old.cell != cell;
}
