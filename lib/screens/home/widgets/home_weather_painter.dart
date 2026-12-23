import 'dart:ui';

import '../../../game/ambience/weather.dart';
import '../../../game/painters/pixel_noise.dart';
import '../../../game/painters/puddle_painter.dart';
import '../../../game/painters/snow_cover_painter.dart';
import 'home_terminal_painter.dart';

/// What the weather leaves on the home scene (roadmap 6.2): snow lying on
/// the roof, the clock, the window ledges, the awning, along the walls and
/// the road; puddles on the paving and the road, and drips from the awning
/// in the rain. Drawn before the light of the hour, so it dims at night.
final class HomeWeatherPainter {
  const HomeWeatherPainter({
    required this.terminal,
    required this.roadTop,
    required this.size,
  });

  final HomeTerminalPainter terminal;
  final double roadTop;
  final Size size;

  double get _u => terminal.unit;
  double get _base => terminal.base;

  void paint(Canvas canvas, Weather weather, double clock) {
    switch (weather) {
      case Weather.snow:
        _snow(canvas);
      case Weather.rain:
        _rain(canvas, clock);
      case Weather.clear:
        break;
    }
  }

  void _snow(Canvas canvas) {
    final u = _u;
    final w = size.width;
    final snow = SnowCoverPainter(pixel: u);
    final roofTop = _base - HomeTerminalPainter.height * u;
    snow
      ..layer(canvas, 0, w, roofTop, thick: 2, seed: 1)
      ..icicles(canvas, 0, w, _base - 35 * u, 2);
    final clockX = w / 2 - 5.5 * u;
    snow.layer(canvas, clockX + u, clockX + 10 * u, _base - 34 * u, seed: 3);
    for (final cell in terminal.cells) {
      if (cell == -1 || cell == 0) continue;
      final x = terminal.cellLeft(cell);
      snow
        ..layer(canvas, x + 3 * u, x + 13 * u, _base - 32 * u, seed: cell)
        ..layer(canvas, x + 3 * u, x + 13 * u, _base - 24 * u, seed: cell + 50);
    }
    snow
      ..layer(canvas, 0, w, _base - 21 * u, seed: 4)
      ..icicles(canvas, 0, w, _base - 15 * u, 6);
    _ground(canvas, snow);
  }

  /// Drifts against the wall and the curb, a bank on the road's edges and
  /// a few flakes settled on the road.
  void _ground(Canvas canvas, SnowCoverPainter snow) {
    final u = _u;
    final w = size.width;
    snow
      ..layer(canvas, 0, w, _base + u, seed: 8)
      ..layer(canvas, 0, w, roadTop, seed: 9)
      ..layer(canvas, 0, w, roadTop + 2 * u, seed: 10)
      ..layer(canvas, 0, w, size.height, thick: 2, seed: 11);
    final fill = Paint()
      ..isAntiAlias = false
      ..color = SnowCoverPainter.snow.withValues(alpha: 0.55);
    final road = size.height - roadTop;
    for (var i = 0; i < (w / u / 6).ceil(); i++) {
      final x = PixelNoise.unit(i, 12) * w;
      final y = roadTop + 4 * u + PixelNoise.unit(i, 13) * (road - 8 * u);
      canvas.drawRect(Rect.fromLTWH(x, y, u, u), fill);
    }
  }

  void _rain(Canvas canvas, double clock) {
    final u = _u;
    final paving = PuddlePainter(pixel: u);
    for (final cell in terminal.cells) {
      if (cell >= 0 || (-cell * 2 - 1) % 4 != 3) continue;
      final x = terminal.cellLeft(cell) + 8 * u;
      paving.paint(canvas, Offset(x, roadTop - 3 * u), 12, clock, cell);
    }
    final road = PuddlePainter(pixel: u, dark: true);
    final count = (size.width / (48 * u)).ceil() + 1;
    for (var i = 0; i < count; i++) {
      final x = (i + PixelNoise.unit(i, 21) * 0.5) * 48 * u;
      road.paint(
        canvas,
        Offset(x, roadTop + (i.isEven ? 8 : 25) * u),
        16 + (PixelNoise.unit(i, 23) * 8).floor(),
        clock,
        i + 40,
      );
    }
    _drips(canvas, clock);
  }

  /// Drops running off the awning's scallops onto the paving.
  void _drips(Canvas canvas, double clock) {
    final u = _u;
    final top = _base - 16 * u;
    final fall = _base + 6 * u - top;
    final fill = Paint()
      ..isAntiAlias = false
      ..color = const Color(0xFFBFD4E8);
    final start = terminal.cellLeft(terminal.cells.first);
    var i = 0;
    for (var x = start + 2 * u; x < size.width; x += 8 * u, i++) {
      if (PixelNoise.unit(i, 24) > 0.5) continue;
      final k = (clock / 1.1 + PixelNoise.unit(i, 25)) % 1;
      final y = top + k * k * fall;
      canvas.drawRect(Rect.fromLTWH(x, y, u, 2 * u), fill);
    }
  }
}
