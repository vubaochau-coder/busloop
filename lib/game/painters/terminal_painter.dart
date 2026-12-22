import 'dart:math' as math;
import 'dart:ui';

import '../layout/scene_layout.dart';

/// The terminal over the passenger zone (roadmap 5, 6.2): a brick front
/// with one open door above each column, so the faded back row looks like
/// passengers stepping out to wait for their bus, a striped awning, a
/// clock and a roof under a sky with drifting clouds. Drawn up from the
/// doorstep, in zone sprite pixels; whatever does not fit is cut off at
/// the top of the screen.
final class TerminalPainter {
  const TerminalPainter(this.layout);

  final SceneLayout layout;

  /// Colors of the terminal, also drawn on the home screen.
  static const brick = Color(0xFFB5653F);
  static const mortar = Color(0xFF94502F);
  static const frame = Color(0xFF6E3A26);
  static const inside = Color(0xFF2B2533);
  static const insideLight = Color(0xFF3D3547);
  static const glass = Color(0xFF7FA8C9);
  static const trim = Color(0xFFE9DDBE);
  static const awning = Color(0xFF4F8EDB);
  static const shade = Color(0x40000000);
  static const roof = Color(0xFF4A4F57);
  static const sky = Color(0xFF8FC6E8);
  static const cloud = Color(0xFFF4F8FB);
  static const hand = Color(0xFF1E2128);

  /// Warm light behind the glass at night (roadmap 6.2).
  static const lamp = Color(0xFFFFD98A);
  static const lampDim = Color(0xFFE8B45E);

  /// Sprite pixels from the doorstep up to the roof line.
  static const double height = 36;

  double get _px => layout.zoneTile / 16;
  double get _base => layout.doorstepY;

  /// The rectangle [left], [top] (sprite pixels; top counted up from the
  /// doorstep), [width] × [high] pixels, with [left] from x = [x].
  Rect _box(double x, double left, double top, double width, double high) =>
      Rect.fromLTWH(x + left * _px, _base - top * _px, width * _px, high * _px);

  /// Bottom of the sky: the top of the roof.
  double get skyBottom => _box(0, 0, height, 1, 1).top;

  /// Lit windows, door panes and clock face, drawn after the night light
  /// so that they glow.
  void paintLights(Canvas canvas, double clock) {
    final fill = Paint();
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, layout.size.width, _base));
    for (var cell = _firstCell; cell <= _lastCell; cell++) {
      final x = layout.zoneLeft + cell * layout.zoneTile;
      if (cell >= 0 && cell < layout.columnCount) {
        canvas
          ..drawRect(_box(x, 2, 14, 2, 14), fill..color = lampDim)
          ..drawRect(_box(x, 12, 14, 2, 14), fill);
      } else {
        canvas.drawRect(_box(x, 4, 11, 8, 6), fill..color = lamp);
      }
    }
    final clockX = layout.size.width / 2 - 4.5 * _px;
    canvas
      ..drawRect(_box(clockX, 1, 30, 7, 7), fill..color = lamp)
      ..restore();
    _hands(canvas, clockX, clock);
  }

  void paint(Canvas canvas, double clock) {
    final width = layout.size.width;
    final fill = Paint();
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, width, _base));
    canvas.drawRect(
      Rect.fromLTRB(0, 0, width, _box(0, 0, height, 1, 1).top),
      fill..color = sky,
    );
    _clouds(canvas, clock, fill);
    canvas.drawRect(
      Rect.fromLTRB(0, _box(0, 0, height, 1, 1).top, width, _base),
      fill..color = brick,
    );
    _bricks(canvas, fill);
    _roofLine(canvas, fill);
    for (var cell = _firstCell; cell <= _lastCell; cell++) {
      _cell(canvas, cell, fill);
    }
    _awningBand(canvas, fill);
    _clock(canvas, clock, fill);
    canvas.restore();
  }

  /// Cells of 16 pixels, lined up with the columns, from screen edge to
  /// screen edge: cell 0 is the first column.
  int get _firstCell => -(layout.zoneLeft / layout.zoneTile).ceil();
  int get _lastCell =>
      ((layout.size.width - layout.zoneLeft) / layout.zoneTile).ceil();

  void _bricks(Canvas canvas, Paint fill) {
    fill.color = mortar;
    final width = layout.size.width;
    for (var row = 1; row * 4 < height; row++) {
      final y = _box(0, 0, row * 4, 1, 1).top;
      canvas.drawRect(Rect.fromLTWH(0, y, width, _px), fill);
      final shift = row.isEven ? 0.0 : 4.0;
      for (var x = shift * _px; x < width; x += 8 * _px) {
        canvas.drawRect(Rect.fromLTWH(x, y - 3 * _px, _px, 3 * _px), fill);
      }
    }
  }

  void _roofLine(Canvas canvas, Paint fill) {
    final width = layout.size.width;
    final band = _box(0, 0, height, 1, 4);
    canvas
      ..drawRect(
        Rect.fromLTRB(0, band.top, width, band.bottom),
        fill..color = roof,
      )
      ..drawRect(
        Rect.fromLTRB(0, band.bottom, width, band.bottom + _px),
        fill..color = trim,
      );
  }

  /// A door over a column, a window elsewhere.
  void _cell(Canvas canvas, int cell, Paint fill) {
    final x = layout.zoneLeft + cell * layout.zoneTile;
    final door = cell >= 0 && cell < layout.columnCount;
    if (!door) {
      canvas
        ..drawRect(_box(x, 3, 12, 10, 8), fill..color = frame)
        ..drawRect(_box(x, 4, 11, 8, 6), fill..color = glass)
        ..drawRect(_box(x, 5, 10, 2, 1), fill..color = cloud)
        ..drawRect(_box(x, 3, 4, 10, 1), fill..color = trim);
      return;
    }
    canvas
      ..drawRect(_box(x, 1, 15, 14, 15), fill..color = frame)
      ..drawRect(_box(x, 2, 14, 12, 14), fill..color = inside)
      ..drawRect(_box(x, 2, 14, 12, 4), fill..color = insideLight)
      ..drawRect(_box(x, 2, 14, 2, 14), fill..color = glass)
      ..drawRect(_box(x, 12, 14, 2, 14), fill..color = glass)
      ..drawRect(_box(x, 1, 15, 1, 1), fill..color = brick)
      ..drawRect(_box(x, 14, 15, 1, 1), fill..color = brick);
  }

  /// The striped awning over the doors, scalloped, with its shadow.
  void _awningBand(Canvas canvas, Paint fill) {
    final width = layout.size.width;
    final top = _box(0, 0, 21, 1, 1).top;
    canvas
      ..drawRect(
        Rect.fromLTWH(0, top + 5 * _px, width, _px),
        fill..color = shade,
      )
      ..drawRect(Rect.fromLTWH(0, top, width, 4 * _px), fill..color = trim);
    fill.color = awning;
    final start =
        layout.zoneLeft - (layout.zoneLeft / (8 * _px)).ceil() * 8 * _px;
    for (var x = start; x < width; x += 8 * _px) {
      canvas
        ..drawRect(Rect.fromLTWH(x, top, 4 * _px, 4 * _px), fill)
        ..drawRect(Rect.fromLTWH(x + _px, top + 4 * _px, 2 * _px, _px), fill);
    }
    fill.color = trim;
    for (var x = start + 4 * _px; x < width; x += 8 * _px) {
      canvas.drawRect(
        Rect.fromLTWH(x + _px, top + 4 * _px, 2 * _px, _px),
        fill,
      );
    }
  }

  /// A round clock in the middle of the front, its hands turning.
  void _clock(Canvas canvas, double clock, Paint fill) {
    final x = layout.size.width / 2 - 4.5 * _px;
    canvas
      ..drawRect(_box(x, 0, 31, 9, 9), fill..color = frame)
      ..drawRect(_box(x, 1, 30, 7, 7), fill..color = trim);
    fill.color = brick;
    for (final (left, top) in [
      (0.0, 31.0),
      (8.0, 31.0),
      (0.0, 23.0),
      (8.0, 23.0),
    ]) {
      canvas.drawRect(_box(x, left, top, 1, 1), fill);
    }
    _hands(canvas, x, clock);
  }

  void _hands(Canvas canvas, double x, double clock) {
    final center = _box(x, 4.5, 26.5, 1, 1).topLeft;
    final pen = Paint()
      ..color = hand
      ..strokeWidth = _px
      ..strokeCap = StrokeCap.square;
    for (final (speed, length) in [(0.5, 3.0), (0.05, 2.0)]) {
      final angle = clock * speed;
      final tip = Offset(math.sin(angle), -math.cos(angle)) * length * _px;
      canvas.drawLine(center, center + tip, pen);
    }
  }

  /// Two pixel clouds drifting right, coming back in from the left.
  void _clouds(Canvas canvas, double clock, Paint fill) {
    final width = layout.size.width;
    final span = width + 24 * _px;
    fill.color = cloud;
    for (final (start, rise, speed) in [(0.1, 44.0, 6.0), (0.6, 50.0, 4.0)]) {
      final x = (start * span + clock * speed) % span - 24 * _px;
      canvas
        ..drawRect(_box(x, 4, rise, 14, 3), fill)
        ..drawRect(_box(x, 8, rise + 2, 7, 2), fill)
        ..drawRect(_box(x, 0, rise - 2, 22, 2), fill);
    }
  }
}
