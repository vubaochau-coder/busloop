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
  /// Drawn before the bus, added to the road. Drawn straight in screen
  /// space, both ways the same, with no mirroring of the canvas and no
  /// blur (a mirrored blur drew the westbound beams short, then long):
  /// three nested lobes, each fading toward its far end, give the soft
  /// edge.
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
      );
    for (final scale in [1.0, 0.8, 0.6]) {
      canvas.drawPath(
        _lobe(bulb, dir, length * scale, scale),
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = Gradient.linear(
            bulb,
            bulb.translate(dir * length * scale, 0),
            [
              _beam.withValues(alpha: 0.3),
              _beam.withValues(alpha: 0.14),
              _beam.withValues(alpha: 0),
            ],
            [0, 0.55, 1],
          ),
      );
    }
    canvas.restore();
  }

  /// A lobe from the bulb at [bulb] pointing [dir] (1 east, -1 west),
  /// [length] long, spreading down onto the road by [spread] of its full
  /// width: narrow at the bulb, rounded at the far end.
  Path _lobe(Offset bulb, double dir, double length, double spread) {
    final up = 2 * unit * spread;
    final down = 7 * unit * spread;
    Offset at(double x, double y) => bulb.translate(dir * x, y);
    final tip = at(length * 0.85, -up);
    final end = at(length, 0);
    final low = at(length * 0.85, down);
    final mid = at(length * 0.5, down);
    final start = at(0, unit);
    final top = at(length * 0.5, -up);
    final begin = at(0, -unit);
    return Path()
      ..moveTo(begin.dx, begin.dy)
      ..quadraticBezierTo(top.dx, top.dy, tip.dx, tip.dy)
      ..quadraticBezierTo(end.dx, end.dy, low.dx, low.dy)
      ..quadraticBezierTo(mid.dx, mid.dy, start.dx, start.dy)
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
