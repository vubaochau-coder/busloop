import 'dart:ui';

import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';

/// Turn signals and reversing lights of the city bus (roadmap 10), drawn
/// over it. [pixel] is one sprite pixel.
final class SignalLampPainter {
  const SignalLampPainter(this.pixel);

  final double pixel;

  static const signal = Color(0xFFFFA62B);
  static const reverse = Color(0xFFFFFFFF);

  /// Signals and reversing lights across from the middle, sprite pixels.
  static const double signalSide = 6;
  static const double reverseSide = 4;

  /// Times a second the signals change between lit and dark.
  static const double blinks = 5.5;

  static bool litAt(double now) => (now * blinks).floor().isEven;

  /// The lamps of a bus of [length] at [pose]: it signals to [side] (-1
  /// left, 1 right, 0 none); [backing] lights the reversing lights and
  /// signals on both sides.
  void paint(
    Canvas canvas,
    Pose pose,
    int length,
    double now, {
    int side = 0,
    bool backing = false,
  }) {
    final signals = litAt(now) && (backing || side != 0);
    if (!signals && !backing) return;
    final half = busPixelLength(length) / 2;
    canvas
      ..save()
      ..translate(pose.center.dx, pose.center.dy)
      ..rotate(pose.angle)
      ..scale(pixel * pose.scale);
    if (backing) {
      for (final x in [-reverseSide, reverseSide]) {
        _lamp(canvas, Offset(x, half - 1), const Size(3, 2), reverse, 7);
      }
    }
    if (signals) {
      for (final way in backing ? const [-1, 1] : [side]) {
        for (final y in [2.5 - half, half - 3.5]) {
          final at = Offset(way * signalSide, y);
          _lamp(canvas, at, const Size(2, 3), signal, 5);
        }
      }
    }
    canvas.restore();
  }

  /// One lamp in the middle of its [glow] pixels of light.
  void _lamp(Canvas canvas, Offset at, Size size, Color color, double glow) {
    canvas
      ..drawCircle(
        at,
        glow,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = Gradient.radial(at, glow, [
            color.withValues(alpha: 0.42),
            color.withValues(alpha: 0),
          ]),
      )
      ..drawRect(
        Rect.fromCenter(center: at, width: size.width, height: size.height),
        Paint()..color = color,
      );
  }
}
