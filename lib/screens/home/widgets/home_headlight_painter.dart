import 'dart:ui';

/// The lights of the buses driving by on the home screen at night
/// (roadmap 6.2), the buses seen from the side: from the headlamp a soft
/// lobe of warm light along the road, brightest at the bulb and fading to
/// a blurred rounded end, kept in the bus's lane; then the lit headlamp and
/// a small red glow on the tail lamp. [unit] is one sprite pixel.
final class HomeHeadlightPainter {
  const HomeHeadlightPainter(this.unit);

  final double unit;

  static const _beam = Color(0xFFFFD27A);
  static const _tail = Color(0xFFFF4B3E);
  static const _lamp = Color(0xFFFFFBEA);

  /// Length of a beam, in pixels.
  static const double reach = 30;

  /// The beam from the headlamp at [bulb], ahead of the bus when it drives
  /// east ([east]) or west, inside the lane band from [top] to [bottom].
  /// Drawn before the bus, added to the road.
  void paintBeam(
    Canvas canvas,
    Offset bulb,
    bool east, {
    required double top,
    required double bottom,
  }) {
    final dir = east ? 1.0 : -1.0;
    final length = reach * unit;
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          bulb.dx - length - 4 * unit,
          top,
          bulb.dx + length + 4 * unit,
          bottom,
        ),
      )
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
              _beam.withValues(alpha: 0.8),
              _beam.withValues(alpha: 0.4),
              _beam.withValues(alpha: 0),
            ],
            [0, 0.55, 1],
          ),
      )
      ..restore();
  }

  /// A lobe pointing along +x from the bulb at the origin, spreading down
  /// onto the road: narrow at the bulb, rounded at the far end.
  Path _lobe(double length) {
    final up = 2 * unit;
    final down = 7 * unit;
    return Path()
      ..moveTo(0, -unit)
      ..quadraticBezierTo(length * 0.5, -up, length * 0.85, -up)
      ..quadraticBezierTo(length, 0, length * 0.85, down)
      ..quadraticBezierTo(length * 0.5, down, 0, unit)
      ..close();
  }

  /// The lit headlamp at [bulb] and a soft red glow on the tail lamp at
  /// [tail], drawn over the bus.
  void paintLamps(Canvas canvas, Offset bulb, Offset tail) {
    canvas
      ..drawRect(
        Rect.fromLTWH(bulb.dx - unit, bulb.dy - unit, 2 * unit, 2 * unit),
        Paint()
          ..isAntiAlias = false
          ..color = _lamp,
      )
      ..drawCircle(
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
