import 'dart:ui';

import '../../../game/painters/street_lamp_painter.dart';

/// Tall street lamps on the home screen's sidewalk, seen from the front
/// (roadmap 6.2): a dark pole rising past the roof, an arm, and a shade
/// hanging from it, grey by day. At night the bulb glows and a faint cone
/// of light falls to a bright oval on the sidewalk under it. [paintPosts] goes before the
/// light of the hour, [paintGlow] after it and before passengers and
/// buses. [unit] is one sprite pixel; each lamp stands at x in [xs], foot
/// at y = [foot], its arm reaching toward the middle of [width].
final class HomeLampPainter {
  const HomeLampPainter({
    required this.xs,
    required this.foot,
    required this.unit,
    required this.width,
  });

  final List<double> xs;
  final double foot;
  final double unit;
  final double width;

  static const _pole = Color(0xFF3E434B);
  static const _poleLight = Color(0xFF6A717C);
  static const _frame = Color(0xFF23272D);
  static const _glass = Color(0xFFAEB6C2);
  static const _beam = Color(0xFFFFE3A0);

  /// Pixels from the foot to the top of the arm.
  static const double height = 52;

  /// Pixels from the foot up to the bottom of the shade.
  static const double _bulbUp = 45;

  /// Which way the arm of the lamp at [x] reaches: toward the middle.
  double _side(double x) => x < width / 2 ? 1 : -1;

  Rect _box(double x, double left, double up, double w, double h) =>
      Rect.fromLTWH(x + left * unit, foot - up * unit, w * unit, h * unit);

  void paintPosts(Canvas canvas) {
    final fill = Paint()..isAntiAlias = false;
    for (final x in xs) {
      final side = _side(x);
      final shade = x + side * 7 * unit;
      canvas
        ..drawRect(_box(x, -2, 3, 4, 3), fill..color = _frame)
        ..drawRect(_box(x, -1, height, 2, height - 3), fill..color = _pole)
        ..drawRect(_box(x, -1, height, 1, height - 3), fill..color = _poleLight)
        ..drawRect(
          Rect.fromLTRB(
            side > 0 ? x : shade,
            foot - height * unit,
            side > 0 ? shade : x,
            foot - (height - 2) * unit,
          ),
          fill..color = _pole,
        )
        ..drawRect(_box(shade, -1, height - 2, 2, 2), fill..color = _frame)
        ..drawRect(_box(shade, -3, height - 4, 6, 2), fill)
        ..drawRect(_box(shade, -4, height - 6, 8, 1), fill)
        ..drawRect(_box(shade, -2, _bulbUp + 1, 4, 1), fill..color = _glass);
    }
  }

  void paintGlow(Canvas canvas) {
    for (final x in xs) {
      final shade = x + _side(x) * 7 * unit;
      _cone(canvas, shade);
      _pool(canvas, Offset((x + shade) / 2, foot - 1.5 * unit));
      final bulb = Offset(shade, foot - _bulbUp * unit);
      canvas
        ..drawCircle(
          bulb,
          9 * unit,
          Paint()
            ..shader = Gradient.radial(bulb, 9 * unit, [
              _beam.withValues(alpha: 0.7),
              _beam.withValues(alpha: 0),
            ]),
        )
        ..drawRect(
          _box(shade, -2, _bulbUp + 1, 4, 1),
          Paint()
            ..isAntiAlias = false
            ..color = StreetLampPainter.lit,
        );
    }
  }

  /// A faint widening beam from the shade at [x] down to the sidewalk.
  void _cone(Canvas canvas, double x) {
    final top = foot - _bulbUp * unit;
    final bottom = foot - 1.5 * unit;
    final beam = Path()
      ..moveTo(x - 3 * unit, top)
      ..lineTo(x + 3 * unit, top)
      ..lineTo(x + 16 * unit, bottom)
      ..lineTo(x - 16 * unit, bottom)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = Gradient.linear(
          Offset(x, top),
          Offset(x, bottom),
          [
            _beam.withValues(alpha: 0.42),
            _beam.withValues(alpha: 0.16),
            _beam.withValues(alpha: 0),
          ],
          [0, 0.7, 1],
        ),
    );
  }

  /// A flat oval of light on the sidewalk, centered at [at], level with
  /// the foot of the pole; it stays on the sidewalk.
  void _pool(Canvas canvas, Offset at) {
    final radius = 18 * unit;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, foot - 7 * unit, width, foot + unit))
      ..translate(at.dx, at.dy)
      ..scale(1, 0.25)
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = Gradient.radial(
            Offset.zero,
            radius,
            [
              _beam.withValues(alpha: 0.7),
              _beam.withValues(alpha: 0.4),
              _beam.withValues(alpha: 0),
            ],
            [0, 0.6, 1],
          ),
      )
      ..restore();
  }
}
