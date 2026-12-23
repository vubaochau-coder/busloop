import 'dart:ui';

import '../../../game/ambience/ambience.dart';
import '../../../game/ambience/weather.dart';
import '../../../game/painters/pixel_noise.dart';
import '../../../game/painters/snow_cover_painter.dart';
import '../../../game/painters/lit_sprite_painter.dart';
import '../../../game/sprites/snowman_pixels.dart';
import 'home_passenger_painter.dart';
import 'home_terminal_painter.dart';

/// The winter look of the home scene (roadmap 6.2): snow lying on the
/// roof, the clock, the window ledges and the awning, along the wall, the
/// curb and the road, and a snowman by an empty door. Drawn after the
/// light of the hour, in a light of its own, so the snow stays bright.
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

  void paint(Canvas canvas, Ambience ambience) {
    if (ambience.weather != Weather.snow) return;
    final u = _u;
    final w = size.width;
    final snow = SnowCoverPainter(pixel: u, phase: ambience.phase);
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
    _ground(canvas, snow, ambience);
  }

  /// Drifts against the wall and the curb, a bank on the road's edges, a
  /// few flakes settled on the road and the snowman by a door where
  /// nobody waits.
  void _ground(Canvas canvas, SnowCoverPainter snow, Ambience ambience) {
    final u = _u;
    final w = size.width;
    snow
      ..layer(canvas, 0, w, _base + u, seed: 8)
      ..layer(canvas, 0, w, roadTop, seed: 9)
      ..layer(canvas, 0, w, roadTop + 2 * u, seed: 10)
      ..layer(canvas, 0, w, size.height, thick: 2, seed: 11);
    final fill = Paint()
      ..isAntiAlias = false
      ..color = SnowCoverPainter.lit(const Color(0x8CF6F9FC), ambience.phase);
    final road = size.height - roadTop;
    for (var i = 0; i < (w / u / 6).ceil(); i++) {
      final x = PixelNoise.unit(i, 12) * w;
      final y = roadTop + 4 * u + PixelNoise.unit(i, 13) * (road - 8 * u);
      canvas.drawRect(Rect.fromLTWH(x, y, u, u), fill);
    }
    LitSpritePainter(
      snowmanPixels,
      snowmanColors,
      pixel: u,
      phase: ambience.phase,
    ).paintOn(
      canvas,
      Offset(
        terminal.cellLeft(HomePassengerPainter.snowmanCell) + 8 * u,
        roadTop - u,
      ),
    );
  }
}
