import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

import '../../../engine/model/bus_color.dart';
import '../../../game/ambience/ambience.dart';
import '../../../game/ambience/day_phase.dart';
import '../../../game/painters/ambience_painter.dart';
import '../../../game/painters/terminal_painter.dart';
import '../../../game/painters/winter_wear_painter.dart';
import '../../../game/ambience/weather.dart';
import '../../../game/sprites/sprite_sheet.dart';
import 'bus_side_pixels.dart';
import 'home_bus_sprites.dart';
import 'home_headlight_painter.dart';
import 'home_lamp_painter.dart';
import 'home_terminal_painter.dart';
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
  static const _shadow = Color(0x59000000);

  /// Passengers at the doors, from the middle out (null: nobody there).
  static const _waiting = [
    BusColor.red,
    BusColor.blue,
    BusColor.yellow,
    null,
    BusColor.green,
    BusColor.purple,
    BusColor.orange,
    null,
  ];

  /// Buses on each lane: color and length in tiles.
  static const _eastbound = [
    (BusColor.yellow, 3),
    (BusColor.red, 2),
    (BusColor.green, 2),
  ];
  static const _westbound = [
    (BusColor.blue, 2),
    (BusColor.purple, 3),
    (BusColor.orange, 2),
  ];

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
    )..paintPosts(canvas);
    final air = AmbiencePainter(ambience, pixel: unit)
      ..paintLight(canvas, Offset.zero & size);
    HomeWeatherPainter(
      terminal: terminal,
      roadTop: roadTop,
      size: size,
    ).paint(canvas, ambience);
    air.paintSky(
      canvas,
      Rect.fromLTRB(0, 0, size.width, base - HomeTerminalPainter.height * unit),
      time,
    );
    if (ambience.phase == DayPhase.night) {
      terminal.paintLights(canvas, time);
      lamps.paintGlow(canvas);
    }
    _passengers(canvas, terminal, roadTop - unit, time);
    _traffic(canvas, size, roadTop, time);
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

  /// A passenger at most doors, feet on [feet], hopping now and then.
  void _passengers(
    Canvas canvas,
    HomeTerminalPainter terminal,
    double feet,
    double time,
  ) {
    final sheet = SpriteSheet.instance;
    final paint = SpriteSheet.paintFor();
    for (final cell in terminal.cells) {
      final turn = cell < 0 ? -cell * 2 - 1 : cell * 2;
      final color = _waiting[turn % _waiting.length];
      if (color == null) continue;
      final beat = (time * 1.5 + turn * 0.37) % 4;
      final hop = beat < 0.25 ? unit : 0.0;
      final top = feet - 16 * unit - hop;
      final box = Offset(terminal.cellLeft(cell), top) & Size.square(16 * unit);
      canvas.drawImageRect(
        sheet.passengers[color]!,
        const Rect.fromLTWH(0, 0, 16, 16),
        box,
        paint,
      );
      if (ambience.weather == Weather.snow) {
        const WinterWearPainter().paint(canvas, turn, box);
      }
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

  /// Buses seen from the side, driving west on the far lane and east on
  /// the near one, evenly spaced, each lane at its own speed; at night
  /// with their lights on and their windows lit.
  void _traffic(Canvas canvas, Size size, double roadTop, double time) {
    final span = size.width + 120 * unit;
    final night = ambience.phase == DayPhase.night;
    final lights = HomeHeadlightPainter(unit);
    final buses = [
      for (final (lane, east, speed, wheels) in [
        (_westbound, false, 9.0, 26.0),
        (_eastbound, true, 13.0, 56.0),
      ])
        for (var i = 0; i < lane.length; i++)
          (
            lane[i],
            east,
            Offset(
              _laneX(
                size,
                east,
                (i / lane.length * span + time * speed * unit) % span,
              ),
              roadTop + (wheels - busSideHeight) * unit,
            ),
          ),
    ];
    if (night) {
      for (final ((_, length), east, at) in buses) {
        final (bulb, _) = _lamps(at, length, east);
        lights.paintBeam(
          canvas,
          bulb,
          east,
          top: at.dy,
          bottom: at.dy + (busSideHeight + 1) * unit,
        );
      }
    }
    for (final ((color, length), east, at) in buses) {
      _bus(canvas, at, color, length, east, night);
      if (night) {
        final (bulb, tail) = _lamps(at, length, east);
        lights.paintLamps(canvas, bulb, tail);
      }
    }
  }

  /// A bus with its top middle at [at], facing east or west, and its
  /// shadow on the road.
  void _bus(
    Canvas canvas,
    Offset at,
    BusColor color,
    int length,
    bool east,
    bool night,
  ) {
    final long = busSideLength(length) * unit;
    final high = busSideHeight * unit;
    canvas.drawRect(
      Rect.fromLTWH(
        at.dx - long / 2 + 2 * unit,
        at.dy + high - 2 * unit,
        long - 4 * unit,
        2 * unit,
      ),
      Paint()..color = _shadow,
    );
    final image = HomeBusSprites.of(color, length, lit: night);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(east ? 1 : -1, 1)
      ..drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        Rect.fromLTWH(-long / 2, 0, long, high),
        SpriteSheet.paintFor(),
      )
      ..restore();
  }

  /// The headlamp and the tail lamp of a bus with its top middle at [at].
  (Offset, Offset) _lamps(Offset at, int length, bool east) {
    final dir = east ? 1.0 : -1.0;
    final half = busSideLength(length) / 2;
    final y = at.dy + (busSideLampRow + 1) * unit;
    return (
      Offset(at.dx + dir * (half - 1.5) * unit, y),
      Offset(at.dx - dir * (half - 1.5) * unit, y),
    );
  }

  /// Where a bus [run] pixels along its lane is across the screen.
  double _laneX(Size size, bool east, double run) =>
      east ? run - 60 * unit : size.width + 60 * unit - run;

  @override
  bool shouldRepaint(HomeScenePainter old) =>
      old.unit != unit || old.clock != clock || old.ambience != ambience;
}
