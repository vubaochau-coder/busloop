import 'dart:ui';

/// The lights of the buses driving by on the home screen at night
/// (roadmap 6.2): from each headlamp a soft lobe of warm light, brightest
/// at the bulb and fading to a blurred rounded end, the two lobes touching
/// ahead of the nose, kept in the bus's lane; then lit headlamps and a small
/// red glow on each tail lamp. [unit] is one sprite pixel.
final class HomeHeadlightPainter {
  const HomeHeadlightPainter(this.unit);

  final double unit;

  static const _beam = Color(0xFFFFD27A);
  static const _tail = Color(0xFFFF4B3E);
  static const _lamp = Color(0xFFFFFBEA);

  /// Length of a beam, in pixels: about 1.7 times the width of a bus.
  static const double reach = 26;

  /// Half the height of a lane, in pixels: beams stay inside it.
  static const double _laneHalf = 8.5;

  /// The rows of the two lamps, from the middle of the bus.
  static const _rows = [-5.0, 5.0];

  /// The two beams of a bus at [center], [long] pixels long, driving east
  /// when [east]: soft lobes of warm light, brightest at the bulb, fading
  /// toward a blurred far end, side by side so that they touch ahead of
  /// the nose. Drawn before the bus, added to the road.
  void paintBeams(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final nose = center.dx + dir * (long / 2 - 1) * unit;
    final length = reach * unit;
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          nose - length - 4 * unit,
          center.dy - _laneHalf * unit,
          nose + length + 4 * unit,
          center.dy + _laneHalf * unit,
        ),
      );
    for (final row in _rows) {
      final bulb = Offset(nose, center.dy + row * unit);
      canvas
        ..save()
        ..translate(bulb.dx, bulb.dy)
        ..scale(dir, 1)
        ..drawPath(
          _lobe(length),
          Paint()
            ..blendMode = BlendMode.plus
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit)
            ..shader = Gradient.linear(
              Offset.zero,
              Offset(length, 0),
              [
                _beam.withValues(alpha: 0.85),
                _beam.withValues(alpha: 0.45),
                _beam.withValues(alpha: 0),
              ],
              [0, 0.55, 1],
            ),
        )
        ..restore();
    }
    canvas.restore();
  }

  /// A lobe pointing along +x from the bulb at the origin: narrow at the
  /// bulb, widest past the middle, rounded at the far end.
  Path _lobe(double length) {
    final half = 5 * unit;
    return Path()
      ..moveTo(0, -unit)
      ..quadraticBezierTo(length * 0.45, -half * 1.2, length * 0.8, -half)
      ..quadraticBezierTo(length, -half * 0.6, length, 0)
      ..quadraticBezierTo(length, half * 0.6, length * 0.8, half)
      ..quadraticBezierTo(length * 0.45, half * 1.2, 0, unit)
      ..close();
  }

  /// The lit headlamps on the nose and a soft red glow on each tail lamp,
  /// drawn over the bus.
  void paintLamps(Canvas canvas, Offset center, double long, bool east) {
    final dir = east ? 1.0 : -1.0;
    final x = center.dx + dir * (long / 2 - 1) * unit - unit;
    final tailX = center.dx - dir * (long / 2 - 1) * unit;
    final paint = Paint()
      ..isAntiAlias = false
      ..color = _lamp;
    for (final row in _rows) {
      canvas.drawRect(
        Rect.fromLTWH(x, center.dy + (row - 1) * unit, 2 * unit, 2 * unit),
        paint,
      );
      final tail = Offset(tailX, center.dy + row * unit);
      canvas.drawCircle(
        tail,
        3.5 * unit,
        Paint()
          ..shader = Gradient.radial(tail, 3.5 * unit, [
            _tail.withValues(alpha: 0.55),
            _tail.withValues(alpha: 0),
          ]),
      );
    }
  }
}
