import 'dart:math' as math;
import 'dart:ui';

import '../sprites/bus_pixels.dart';

/// The flame and the cold gas of a rocket (roadmap 10), in sprite pixels
/// around the middle of the bus, front at the top. The flame pushes it
/// forwards and dies down in bends, where jets at its sides turn it; two
/// jets at its nose push it back out of its bay.
final class RocketFirePainter {
  const RocketFirePainter();

  static const _glow = Color(0xFFFFB54D);
  static const _flame = Color(0xFFFFD27A);
  static const _hot = Color(0xFFFFF3B0);
  static const _core = Color(0xFFFFFFFF);
  static const _gas = Color(0xFFAFDBFF);

  /// Turning this fast (radians a second) takes the side jets at full.
  static const double fullTurn = 5;

  /// Share of the full turn below which the side jets stay off.
  static const double _leastTurn = 0.15;

  /// Share of the flame lost in the sharpest bend.
  static const double _flameLost = 0.55;

  /// Where the jets leave the body: across from the middle, and rows from
  /// the front or the back.
  static const double _noseSide = 4;
  static const double _bodySide = 5;
  static const double _noseRow = 5;
  static const double _frontRow = 7;
  static const double _backRow = 8;

  /// The fire of a rocket of [length] tiles. [idle] when it stands;
  /// [turn] in radians a second, clockwise above 0; [backing] out of its
  /// bay; [flicker] from 0 to 1.
  void paint(
    Canvas canvas,
    int length, {
    required double flicker,
    bool idle = false,
    double turn = 0,
    bool backing = false,
  }) {
    final half = busPixelLength(length) / 2;
    final sharp = (turn.abs() / fullTurn).clamp(0.0, 1.0);
    if (backing) {
      for (final x in [-_noseSide, _noseSide]) {
        final from = Offset(x, _noseRow - half);
        _jet(canvas, from, const Offset(0, -1), 9 + flicker * 3);
      }
    } else {
      final share = idle ? 1.0 : 1 - _flameLost * sharp;
      _flameAt(canvas, half, flicker, idle, share);
    }
    if (sharp <= _leastTurn) return;
    // Gas out of one side pushes to the other: the nose is pushed into
    // the bend, the tail out of it.
    final side = turn > 0 ? -1.0 : 1.0;
    final force = 0.4 + 0.6 * sharp;
    _jet(
      canvas,
      Offset(side * _bodySide, _frontRow - half),
      Offset(side, 0),
      (6 + flicker * 3) * force,
    );
    _jet(
      canvas,
      Offset(-side * _bodySide, half - _backRow),
      Offset(-side, 0),
      (4 + flicker * 3) * force,
    );
  }

  /// Cold gas blown [length] pixels along [way], widening and fading.
  void _jet(Canvas canvas, Offset from, Offset way, double length) {
    final fill = Paint()..isAntiAlias = false;
    for (var i = 0; i < length; i++) {
      final k = i / length;
      final wide = (1 + k * 4).roundToDouble();
      fill.color = Color.lerp(
        _core,
        _gas,
        k,
      )!.withValues(alpha: 0.95 * (1 - k * k));
      canvas.drawRect(
        Rect.fromCenter(
          center: from + way * i.toDouble(),
          width: way.dx == 0 ? wide : 1,
          height: way.dy == 0 ? wide : 1,
        ),
        fill,
      );
    }
  }

  /// The flame out of the nozzle at the back row [back], [share] of its full
  /// length: a warm glow, then pixel rows narrowing behind, white at the
  /// core.
  void _flameAt(
    Canvas canvas,
    double back,
    double flicker,
    bool idle,
    double share,
  ) {
    final length = (idle ? 2.5 + flicker * 1.5 : 8 + flicker * 5) * share;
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
    for (final (color, width, reach) in [
      (_flame, idle ? 5 : 7, 1.0),
      (_hot, idle ? 3 : 5, 0.7),
      (_core, idle ? 1 : 3, 0.4),
    ]) {
      fill.color = color;
      _taper(canvas, fill, back, (length * reach).roundToDouble(), width);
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
