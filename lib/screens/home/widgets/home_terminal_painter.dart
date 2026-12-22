import 'dart:math' as math;
import 'dart:ui';

import '../../../game/painters/terminal_painter.dart';

/// The game's terminal (roadmap 5, 6.2) as a backdrop for the home screen:
/// brick front, a roof under the sky, windows and a clock over a striped
/// awning, and an open door every 16 pixels, drawn up from the doorstep
/// at [base] in pixels [unit] wide. The doors line up on the middle of the
/// screen, the clock above the middle.
final class HomeTerminalPainter {
  const HomeTerminalPainter({
    required this.width,
    required this.base,
    required this.unit,
  });

  final double width;
  final double base;
  final double unit;

  /// Pixels from the doorstep up to the top of the roof.
  static const double height = 40;

  /// Left edge of door cell [cell]; cell 0 starts at the middle.
  double cellLeft(int cell) => width / 2 + cell * 16 * unit;

  /// Door cells from screen edge to screen edge.
  Iterable<int> get cells {
    final half = (width / 2 / (16 * unit)).ceil();
    return [for (var i = -half; i < half; i++) i];
  }

  Rect _box(double x, double left, double top, double w, double h) =>
      Rect.fromLTWH(x + left * unit, base - top * unit, w * unit, h * unit);

  /// Lit windows, door panes and clock face, drawn after the night light
  /// so that they glow (roadmap 6.2).
  void paintLights(Canvas canvas, double clock) {
    final fill = Paint()..isAntiAlias = false;
    for (final cell in cells) {
      final x = cellLeft(cell);
      fill.color = TerminalPainter.lampDim;
      canvas
        ..drawRect(_box(x, 2, 14, 2, 14), fill)
        ..drawRect(_box(x, 12, 14, 2, 14), fill);
      if (cell != -1 && cell != 0) {
        canvas.drawRect(
          _box(x, 4, 31, 8, 6),
          fill..color = TerminalPainter.lamp,
        );
      }
    }
    final x = width / 2 - 5.5 * unit;
    fill.color = TerminalPainter.lamp;
    canvas
      ..drawRect(_box(x, 2, 33, 7, 9), fill)
      ..drawRect(_box(x, 1, 32, 9, 7), fill);
    _hands(canvas, x, clock);
  }

  void paint(Canvas canvas, double clock) {
    final fill = Paint()..isAntiAlias = false;
    canvas.drawRect(
      Rect.fromLTRB(0, base - (height - 5) * unit, width, base),
      fill..color = TerminalPainter.brick,
    );
    _bricks(canvas, fill);
    canvas
      ..drawRect(
        _box(0, 0, height, width / unit, 4),
        fill..color = TerminalPainter.roof,
      )
      ..drawRect(
        _box(0, 0, height - 4, width / unit, 1),
        fill..color = TerminalPainter.trim,
      );
    for (final cell in cells) {
      _door(canvas, cellLeft(cell), fill);
      if (cell != -1 && cell != 0) _window(canvas, cellLeft(cell), fill);
    }
    _awningBand(canvas, fill);
    _clock(canvas, clock, fill);
  }

  void _bricks(Canvas canvas, Paint fill) {
    fill.color = TerminalPainter.mortar;
    for (var row = 1; row * 4 < height - 5; row++) {
      final y = base - row * 4 * unit;
      canvas.drawRect(Rect.fromLTWH(0, y, width, unit), fill);
      final shift = width / 2 + (row.isEven ? 0 : 4) * unit;
      final start = shift - (shift / (8 * unit)).ceil() * 8 * unit;
      for (var x = start; x < width; x += 8 * unit) {
        canvas.drawRect(Rect.fromLTWH(x, y - 3 * unit, unit, 3 * unit), fill);
      }
    }
  }

  void _window(Canvas canvas, double x, Paint fill) {
    canvas
      ..drawRect(_box(x, 3, 32, 10, 8), fill..color = TerminalPainter.frame)
      ..drawRect(_box(x, 4, 31, 8, 6), fill..color = TerminalPainter.glass)
      ..drawRect(_box(x, 5, 30, 2, 1), fill..color = TerminalPainter.cloud)
      ..drawRect(_box(x, 3, 24, 10, 1), fill..color = TerminalPainter.trim);
  }

  void _door(Canvas canvas, double x, Paint fill) {
    canvas
      ..drawRect(_box(x, 1, 15, 14, 15), fill..color = TerminalPainter.frame)
      ..drawRect(_box(x, 2, 14, 12, 14), fill..color = TerminalPainter.inside)
      ..drawRect(
        _box(x, 2, 14, 12, 4),
        fill..color = TerminalPainter.insideLight,
      )
      ..drawRect(_box(x, 2, 14, 2, 14), fill..color = TerminalPainter.glass)
      ..drawRect(_box(x, 12, 14, 2, 14), fill..color = TerminalPainter.glass);
  }

  /// Blue and cream stripes over the doors, scalloped, with a shadow.
  void _awningBand(Canvas canvas, Paint fill) {
    final top = base - 21 * unit;
    canvas
      ..drawRect(
        Rect.fromLTWH(0, top + 5 * unit, width, unit),
        fill..color = TerminalPainter.shade,
      )
      ..drawRect(
        Rect.fromLTWH(0, top, width, 4 * unit),
        fill..color = TerminalPainter.trim,
      );
    final start = cellLeft(cells.first);
    for (var x = start; x < width; x += 8 * unit) {
      fill.color = TerminalPainter.awning;
      canvas
        ..drawRect(Rect.fromLTWH(x, top, 4 * unit, 4 * unit), fill)
        ..drawRect(
          Rect.fromLTWH(x + unit, top + 4 * unit, 2 * unit, unit),
          fill,
        );
      fill.color = TerminalPainter.trim;
      canvas.drawRect(
        Rect.fromLTWH(x + 5 * unit, top + 4 * unit, 2 * unit, unit),
        fill,
      );
    }
  }

  /// A round clock over the middle, its hands turning.
  void _clock(Canvas canvas, double clock, Paint fill) {
    final x = width / 2 - 5.5 * unit;
    canvas
      ..drawRect(_box(x, 1, 34, 9, 11), fill..color = TerminalPainter.frame)
      ..drawRect(_box(x, 0, 33, 11, 9), fill..color = TerminalPainter.frame)
      ..drawRect(_box(x, 2, 33, 7, 9), fill..color = TerminalPainter.trim)
      ..drawRect(_box(x, 1, 32, 9, 7), fill..color = TerminalPainter.trim);
    _hands(canvas, x, clock);
  }

  void _hands(Canvas canvas, double x, double clock) {
    final center = _box(x, 5.5, 28.5, 0, 0).topLeft;
    final hand = Paint()
      ..color = TerminalPainter.hand
      ..strokeWidth = unit
      ..strokeCap = StrokeCap.square;
    for (final (speed, length) in [(0.5, 3.0), (0.05, 2.0)]) {
      final angle = clock * speed;
      final tip = Offset(math.sin(angle), -math.cos(angle)) * length * unit;
      canvas.drawLine(center, center + tip, hand);
    }
  }
}
