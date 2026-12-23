import 'dart:ui';

import '../ambience/weather.dart';
import '../layout/scene_layout.dart';
import '../scene/scenery_spot.dart';
import 'fence_painter.dart';
import 'pixel_noise.dart';
import 'puddle_painter.dart';
import 'snow_cover_painter.dart';

/// What the weather leaves on a level's ground (roadmap 6.2): snow on the
/// terminal's roof, clock, ledges and awning, on the fence rail and in
/// drifts on the lawn; puddles on the lawn and the road in the rain. Never
/// on the passenger zone, the station or the lot, so passengers and buses
/// keep their colors. Drawn before the plants and the light of the hour.
final class WeatherDetailPainter {
  const WeatherDetailPainter(this.layout);

  final SceneLayout layout;

  void paint(
    Canvas canvas,
    Weather weather,
    List<ScenerySpot> scenery,
    double clock,
  ) {
    switch (weather) {
      case Weather.snow:
        _terminalSnow(canvas);
        _fenceSnow(canvas);
        for (final spot in scenery) {
          SnowCoverPainter(
            pixel: spot.pixel,
          ).drift(canvas, spot.foot + Offset(0, spot.pixel), 12);
        }
      case Weather.rain:
        _puddles(canvas, scenery, clock);
      case Weather.clear:
        break;
    }
  }

  void _terminalSnow(Canvas canvas) {
    final l = layout;
    final px = l.zoneTile / 16;
    final base = l.doorstepY;
    final width = l.size.width;
    final snow = SnowCoverPainter(pixel: px);
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(0, 0, width, base));
    snow
      ..layer(canvas, 0, width, base - 36 * px, thick: 2, seed: 1)
      ..layer(canvas, 0, width, base - 21 * px, seed: 4)
      ..icicles(canvas, 0, width, base - 15 * px, 6);
    final clockX = width / 2 - 4.5 * px;
    snow.layer(canvas, clockX, clockX + 9 * px, base - 31 * px, seed: 3);
    final first = -(l.zoneLeft / l.zoneTile).ceil();
    final last = ((width - l.zoneLeft) / l.zoneTile).ceil();
    for (var cell = first; cell <= last; cell++) {
      if (cell >= 0 && cell < l.columnCount) continue;
      final x = l.zoneLeft + cell * l.zoneTile;
      snow
        ..layer(canvas, x + 3 * px, x + 13 * px, base - 12 * px, seed: cell)
        ..layer(canvas, x + 3 * px, x + 13 * px, base - 4 * px, seed: cell + 9);
    }
    canvas.restore();
  }

  void _fenceSnow(Canvas canvas) {
    final px = layout.tile / 16;
    final y = layout.roadBottom - px;
    final (left, right) = FencePainter(layout).opening;
    SnowCoverPainter(pixel: px)
      ..layer(canvas, 0, left, y, seed: 20)
      ..layer(canvas, right, layout.size.width, y, seed: 21);
  }

  /// Pools by half the plants, and three on the road across the screen.
  void _puddles(Canvas canvas, List<ScenerySpot> scenery, double clock) {
    for (var i = 0; i < scenery.length; i++) {
      if (PixelNoise.unit(i, 40) > 0.5) continue;
      final spot = scenery[i];
      PuddlePainter(
        pixel: spot.pixel,
      ).paint(canvas, spot.foot, 10 + (i % 3) * 2, clock, i);
    }
    final l = layout;
    final road = PuddlePainter(pixel: l.tile / 16, dark: true);
    for (final (i, across, down) in [
      (0, 0.2, 0.3),
      (1, 0.55, 0.72),
      (2, 0.85, 0.35),
    ]) {
      road.paint(
        canvas,
        Offset(l.size.width * across, l.roadTop + l.roadHeight * down),
        18,
        clock,
        i + 60,
      );
    }
  }
}
