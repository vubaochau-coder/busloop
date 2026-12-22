import 'dart:math' as math;
import 'dart:ui';

import '../ambience/ambience.dart';
import '../ambience/day_phase.dart';
import '../ambience/weather.dart';

/// The time of day and the weather over a scene (roadmap 6.2), in three
/// layers drawn between the ground and the buses: [paintLight] tints the
/// ground already drawn, [paintSky] adds the dusk glow or the stars and
/// moon, [paintWeather] the rain or snow. Buses and passengers are drawn
/// after it, untouched, so their colors stay as easy to tell apart as by
/// day. [pixel] is one sprite pixel.
final class AmbiencePainter {
  const AmbiencePainter(this.ambience, {required this.pixel});

  final Ambience ambience;
  final double pixel;

  static const _duskLight = Color(0xFFF4CDB4);
  static const _nightLight = Color(0xFF5A6AA0);
  static const _rainLight = Color(0xFFB4BDCB);
  static const _snowLight = Color(0xFFD2DCEA);
  static const _duskGlow = Color(0xA6FF9A5C);
  static const _star = Color(0xFFFFF6D8);
  static const _moon = Color(0xFFF6EBC4);
  static const _moonShade = Color(0xFFD9C994);
  static const _drop = Color(0xA6DCE8F6);
  static const _flake = Color(0xF0FFFFFF);

  /// Rows of the moon, 7 × 7 pixels: `#` lit, `+` a crater.
  static const _moonRows = [
    '..###..',
    '.#####.',
    '###+###',
    '#####+#',
    '##+####',
    '.#####.',
    '..###..',
  ];

  /// Whether nothing changes: a clear day.
  bool get isPlain => ambience == Ambience.clearDay;

  /// The light of the hour and the weather, multiplied over what is
  /// already drawn in [area]: it only ever darkens, so buses, all brighter
  /// than the lot, stand out at least as well as by day.
  void paintLight(Canvas canvas, Rect area) {
    if (isPlain) return;
    final light = _times(_phaseLight, _weatherLight);
    canvas.drawRect(
      area,
      Paint()
        ..color = light
        ..blendMode = BlendMode.multiply,
    );
  }

  /// The dusk glow along the horizon at the bottom of [sky], or the moon
  /// and twinkling stars of a clear night.
  void paintSky(Canvas canvas, Rect sky, double clock) {
    if (sky.isEmpty) return;
    switch (ambience.phase) {
      case DayPhase.day:
        return;
      case DayPhase.dusk:
        final glow = ambience.weather == Weather.clear
            ? _duskGlow
            : _duskGlow.withValues(alpha: 0.3);
        canvas.drawRect(
          sky,
          Paint()
            ..shader = Gradient.linear(sky.topCenter, sky.bottomCenter, [
              glow.withValues(alpha: 0),
              glow,
            ]),
        );
      case DayPhase.night:
        if (ambience.weather != Weather.clear) return;
        _stars(canvas, sky, clock);
        _moonAt(canvas, sky);
    }
  }

  /// Rain streaks or snowflakes over [area], falling with [clock].
  void paintWeather(Canvas canvas, Rect area, double clock) {
    if (ambience.weather == Weather.clear) return;
    canvas
      ..save()
      ..clipRect(area);
    if (ambience.weather == Weather.rain) {
      _rain(canvas, area, clock);
    } else {
      _snow(canvas, area, clock);
    }
    canvas.restore();
  }

  Color get _phaseLight => switch (ambience.phase) {
    DayPhase.day => const Color(0xFFFFFFFF),
    DayPhase.dusk => _duskLight,
    DayPhase.night => _nightLight,
  };

  Color get _weatherLight => switch (ambience.weather) {
    Weather.clear => const Color(0xFFFFFFFF),
    Weather.rain => _rainLight,
    Weather.snow => _snowLight,
  };

  static Color _times(Color a, Color b) =>
      Color.from(alpha: 1, red: a.r * b.r, green: a.g * b.g, blue: a.b * b.b);

  /// Pixels of the drawing, never thinner than one and a half logical
  /// pixels so that rain and stars still show on small screens.
  double get _dot => math.max(pixel, 1.5);

  /// About one star per 24 × 24 sprite pixels; each fades now and then.
  void _stars(Canvas canvas, Rect sky, double clock) {
    final count = (sky.width * sky.height / (24 * 24 * pixel * pixel)).ceil();
    final paint = Paint()..isAntiAlias = false;
    for (var i = 0; i < count; i++) {
      final x = sky.left + _unit(i, 1) * sky.width;
      final y = sky.top + _unit(i, 2) * sky.height * 0.92;
      final beat = (clock * 0.7 + _unit(i, 3) * 5) % 5;
      paint.color = _star.withValues(alpha: beat < 0.4 ? 0.35 : 0.9);
      canvas.drawRect(Rect.fromLTWH(x, y, _dot, _dot), paint);
    }
  }

  /// A round pixel moon high on the right.
  void _moonAt(Canvas canvas, Rect sky) {
    final size = 2 * pixel;
    final left = sky.left + sky.width * 0.8;
    final top = sky.top + sky.height * 0.2;
    final paint = Paint()..isAntiAlias = false;
    for (var row = 0; row < _moonRows.length; row++) {
      for (var col = 0; col < _moonRows[row].length; col++) {
        final c = _moonRows[row][col];
        if (c == '.') continue;
        paint.color = c == '+' ? _moonShade : _moon;
        canvas.drawRect(
          Rect.fromLTWH(left + col * size, top + row * size, size, size),
          paint,
        );
      }
    }
  }

  /// Short slanting streaks, about one per 22 × 22 sprite pixels.
  void _rain(Canvas canvas, Rect area, double clock) {
    final count = (area.width * area.height / (22 * 22 * pixel * pixel)).ceil();
    final paint = Paint()
      ..isAntiAlias = false
      ..color = _drop;
    final fall = area.height + 8 * pixel;
    for (var i = 0; i < count; i++) {
      final speed = (110 + 50 * _unit(i, 4)) * pixel;
      final y = (_unit(i, 2) * fall + clock * speed) % fall - 6 * pixel;
      final x =
          area.left +
          (_unit(i, 1) * area.width - (y / fall) * 30 * pixel) % area.width;
      final top = area.top + y;
      canvas
        ..drawRect(Rect.fromLTWH(x, top, _dot, 3 * pixel), paint)
        ..drawRect(
          Rect.fromLTWH(x - _dot, top + 3 * pixel, _dot, 3 * pixel),
          paint,
        );
    }
  }

  /// Flakes drifting down and swaying, about one per 30 × 30 sprite
  /// pixels.
  void _snow(Canvas canvas, Rect area, double clock) {
    final count = (area.width * area.height / (30 * 30 * pixel * pixel)).ceil();
    final paint = Paint()
      ..isAntiAlias = false
      ..color = _flake;
    final fall = area.height + 4 * pixel;
    final size = math.max(2 * pixel, 2.0);
    for (var i = 0; i < count; i++) {
      final speed = (12 + 10 * _unit(i, 4)) * pixel;
      final y = (_unit(i, 2) * fall + clock * speed) % fall - 2 * pixel;
      final sway = math.sin(clock * 1.2 + _unit(i, 3) * 6.3) * 4 * pixel;
      final x = area.left + (_unit(i, 1) * area.width + sway) % area.width;
      canvas.drawRect(Rect.fromLTWH(x, area.top + y, size, size), paint);
    }
  }

  /// A number in [0, 1) from particle [i] and [salt], the same every frame.
  static double _unit(int i, int salt) {
    var h = (i * 374761393 + salt * 668265263) & 0x7fffffff;
    h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff;
    return (h ^ (h >> 16)) % 10007 / 10007;
  }
}
