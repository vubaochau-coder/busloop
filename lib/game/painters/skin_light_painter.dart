import 'dart:math' as math;
import 'dart:ui';

import '../../economy/bus_skin.dart';
import '../ambience/day_phase.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';

/// The lights a bus shows once tapped, by its skin (roadmap 10): the city
/// bus turns its headlights on, the rocket fires its nozzle. Drawn just
/// before the bus, so the bus covers where they start. [pixel] is one
/// sprite pixel; [phase] makes the headlights stronger at night.
final class SkinLightPainter {
  const SkinLightPainter(this.pixel, {this.phase = DayPhase.day});

  final double pixel;
  final DayPhase phase;

  static const _beamColor = Color(0xFFFFE9A8);
  static const _glow = Color(0xFFFFB54D);
  static const _flame = Color(0xFFFFD27A);
  static const _hot = Color(0xFFFFF3B0);
  static const _core = Color(0xFFFFFFFF);

  /// Headlights across from the middle and how far they reach, in sprite
  /// pixels.
  static const double lampSide = 3.5;
  static const double beamReach = 26;

  /// Whether [skin] shows lights here at all.
  static bool lights(BusSkin skin) => skin != BusSkin.raceCar;

  /// The lights of a bus of [length] with [skin] at [pose]; [idle] when
  /// it waits on the road (a smaller flame), [seed] keeps buses from
  /// flickering together.
  void paint(
    Canvas canvas,
    Pose pose,
    int length,
    BusSkin skin,
    double now, {
    bool idle = false,
    int seed = 0,
  }) {
    if (!lights(skin)) return;
    final long = busPixelLength(length).toDouble();
    canvas
      ..save()
      ..translate(pose.center.dx, pose.center.dy)
      ..rotate(pose.angle)
      ..scale(pixel);
    if (skin == BusSkin.city) {
      _beams(canvas, -long / 2 + 1);
    } else {
      _flameAt(canvas, long / 2, _flicker(now, seed), idle);
    }
    canvas.restore();
  }

  double get _beamAlpha => switch (phase) {
    DayPhase.day => 0.2,
    DayPhase.dusk => 0.24,
    DayPhase.night => 0.3,
  };

  /// One soft light ahead of both lamps on the front row [front]: the two
  /// beams are filled as one shape, so where they cross is no brighter.
  void _beams(Canvas canvas, double front) {
    final alpha = _beamAlpha;
    for (final share in [1.0, 0.8, 0.6]) {
      final reach = beamReach * share;
      final light = Path();
      for (final x in [-lampSide, lampSide]) {
        _addBeam(light, x, front, reach, share);
      }
      canvas.drawPath(
        light,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = Gradient.linear(
            Offset(0, front),
            Offset(0, front - reach),
            [
              _beamColor.withValues(alpha: alpha),
              _beamColor.withValues(alpha: alpha * 0.5),
              _beamColor.withValues(alpha: alpha * 0.12),
              _beamColor.withValues(alpha: 0),
            ],
            [0, 0.4, 0.75, 1],
          ),
      );
    }
  }

  /// Adds to [light] a beam from the lamp at [x], [front], [reach] long,
  /// widening ahead and rounded at its far end; [share] narrows the inner
  /// beam.
  void _addBeam(
    Path light,
    double x,
    double front,
    double reach,
    double share,
  ) {
    const near = 1.2;
    final far = 7 * share;
    final end = front - reach;
    light
      ..moveTo(x - near, front)
      ..lineTo(x - far, end + far)
      ..quadraticBezierTo(x, end - far * 0.6, x + far, end + far)
      ..lineTo(x + near, front)
      ..close();
  }

  /// From 0 to 1, changing quickly and unevenly.
  static double _flicker(double now, int seed) {
    final a = math.sin(now * 37 + seed * 1.7);
    final b = math.sin(now * 23 + seed * 0.9);
    return ((a + b) / 4 + 0.5).clamp(0.0, 1.0);
  }

  /// The flame out of the nozzle at the back row [back]: a warm glow, then
  /// pixel rows narrowing behind, white at the core.
  void _flameAt(Canvas canvas, double back, double flicker, bool idle) {
    final length = idle ? 2.5 + flicker * 1.5 : 8 + flicker * 5;
    final glowAt = Offset(0, back + length * 0.4);
    canvas.drawCircle(
      glowAt,
      length,
      Paint()
        ..shader = Gradient.radial(glowAt, length, [
          _glow.withValues(alpha: 0.45),
          _glow.withValues(alpha: 0),
        ]),
    );
    final fill = Paint()..isAntiAlias = false;
    for (final (color, width, share) in [
      (_flame, idle ? 5 : 7, 1.0),
      (_hot, idle ? 3 : 5, 0.7),
      (_core, idle ? 1 : 3, 0.4),
    ]) {
      fill.color = color;
      _taper(canvas, fill, back, (length * share).roundToDouble(), width);
    }
  }

  /// Rows from [back], [width] pixels wide at first, narrowing by two
  /// pixels a third of the way along each time, [length] rows in all.
  void _taper(
    Canvas canvas,
    Paint fill,
    double back,
    double length,
    int width,
  ) {
    for (var row = 0; row < length; row++) {
      final narrow = (row * 3 / math.max(length, 1)).floor() * 2;
      final w = math.max(1, width - narrow).toDouble();
      canvas.drawRect(Rect.fromLTWH(-w / 2, back + row, w, 1), fill);
    }
  }
}
