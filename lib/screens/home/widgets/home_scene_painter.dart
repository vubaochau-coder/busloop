import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../../../game/ambience/ambience.dart';
import '../../../game/ambience/day_phase.dart';
import '../../../game/painters/ambience_painter.dart';
import '../../../game/painters/terminal_painter.dart';
import 'home_holiday_painter.dart';
import 'home_lamp_painter.dart';
import 'home_passenger_painter.dart';
import 'home_terminal_painter.dart';
import 'home_traffic_painter.dart';
import 'home_weather_painter.dart';

/// The home screen's picture, in the game's pixel art (roadmap 5, 6.2):
/// sky with drifting clouds (the logo goes there), the terminal with
/// passengers in every color waiting at its doors, and the road at the
/// bottom, buses seen from the side driving by both ways, street lamps lit at night. [unit] is one sprite pixel; the
/// picture moves with [clock], in seconds, in the light and weather of
/// [ambience]; passengers and buses keep their colors.
class HomeScenePainter extends CustomPainter {
  HomeScenePainter({
    required this.unit,
    required this.clock,
    this.ambience = Ambience.clearDay,
  }) : super(repaint: clock);

  final double unit;
  final ValueListenable<double> clock;
  final Ambience ambience;

  /// Height of the terminal, sidewalk and road, in pixels: the rest of the
  /// picture is sky.
  static const double groundHeight =
      HomeTerminalPainter.height + 8 + roadHeight;

  /// Height of the road, in pixels: two lanes of buses seen from the side,
  /// each bus in the middle of its lane, clear of the dashed middle
  /// line and of the edges.
  static const double roadHeight = 64;

  static const _paving = Color(0xFFCDD1D6);
  static const _pavingLight = Color(0xFFDADDE1);
  static const _curb = Color(0xFFC9B98F);
  static const _road = Color(0xFF30343B);
  static const _dash = Color(0x8CE8E2CF);

  @override
  void paint(Canvas canvas, Size size) {
    final time = clock.value;
    final roadTop = size.height - roadHeight * unit;
    final base = roadTop - 8 * unit;
    final fill = Paint()..isAntiAlias = false;
    canvas.drawRect(
      Rect.fromLTRB(0, 0, size.width, base),
      fill..color = TerminalPainter.sky,
    );
    _clouds(canvas, size, base, time, fill);
    final terminal = HomeTerminalPainter(
      width: size.width,
      base: base,
      unit: unit,
    )..paint(canvas, time);
    canvas
      ..drawRect(
        Rect.fromLTRB(0, base, size.width, roadTop),
        fill..color = _paving,
      )
      ..drawRect(
        Rect.fromLTWH(0, base, size.width, unit),
        fill..color = _pavingLight,
      );
    _roadway(canvas, size, roadTop, fill);
    final lamps = HomeLampPainter(
      xs: [
        for (final dx in [-80, -32, 32, 80]) size.width / 2 + dx * unit,
      ],
      foot: roadTop - unit,
      unit: unit,
      width: size.width,
    );
    final air = AmbiencePainter(ambience, pixel: unit)
      ..paintLight(canvas, Offset.zero & size)
      ..paintSky(
        canvas,
        Rect.fromLTRB(
          0,
          0,
          size.width,
          base - HomeTerminalPainter.height * unit,
        ),
        time,
      );
    HomeWeatherPainter(
      terminal: terminal,
      roadTop: roadTop,
      size: size,
    ).paint(canvas, ambience);
    final holiday = HomeHolidayPainter(
      terminal: terminal,
      roadTop: roadTop,
      lampXs: lamps.xs,
    )..paint(canvas, ambience, time);
    // The posts stand in front of the terminal and its snow and garland:
    // drawn now, in the same light as the rest of the ground.
    canvas.saveLayer(Offset.zero & size, Paint());
    lamps.paintPosts(canvas);
    air.paintLightOnLayer(canvas, Offset.zero & size);
    canvas.restore();
    holiday.paintCandyPoles(canvas, ambience);
    if (ambience.phase == DayPhase.night) {
      terminal.paintLights(canvas, time);
      lamps.paintGlow(canvas);
    }
    HomePassengerPainter(
      terminal: terminal,
      ambience: ambience,
    ).paint(canvas, roadTop - unit, time);
    HomeTrafficPainter(
      unit: unit,
      roadTop: roadTop,
      night: ambience.phase == DayPhase.night,
    ).paint(canvas, size, time);
    air.paintWeather(canvas, Offset.zero & size, time);
  }

  /// Three clouds drifting right, coming back in from the left.
  void _clouds(Canvas canvas, Size size, double base, double time, Paint fill) {
    final span = size.width + 32 * unit;
    fill.color = TerminalPainter.cloud;
    for (final (start, rise, speed) in [
      (0.05, 0.25, 5.0),
      (0.55, 0.55, 3.0),
      (0.8, 0.85, 4.0),
    ]) {
      final x = (start * span + time * speed * unit) % span - 24 * unit;
      final y = (base - HomeTerminalPainter.height * unit) * rise;
      canvas
        ..drawRect(Rect.fromLTWH(x + 4 * unit, y, 14 * unit, 3 * unit), fill)
        ..drawRect(
          Rect.fromLTWH(x + 8 * unit, y - 2 * unit, 7 * unit, 2 * unit),
          fill,
        )
        ..drawRect(Rect.fromLTWH(x, y + 3 * unit, 22 * unit, 2 * unit), fill);
    }
  }

  void _roadway(Canvas canvas, Size size, double roadTop, Paint fill) {
    canvas
      ..drawRect(
        Rect.fromLTRB(0, roadTop, size.width, size.height),
        fill..color = _road,
      )
      ..drawRect(
        Rect.fromLTWH(0, roadTop, size.width, unit),
        fill..color = _curb,
      );
    fill.color = _dash;
    final y = roadTop + 33 * unit;
    for (var x = 2 * unit; x < size.width; x += 10 * unit) {
      canvas.drawRect(Rect.fromLTWH(x, y, 6 * unit, unit), fill);
    }
  }

  @override
  bool shouldRepaint(HomeScenePainter old) =>
      old.unit != unit || old.clock != clock || old.ambience != ambience;
}
