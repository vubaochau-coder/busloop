import 'dart:ui';

import '../ambience/ambience.dart';
import '../ambience/weather.dart';
import '../layout/scene_layout.dart';
import '../scene/scenery_spot.dart';
import 'fence_painter.dart';
import 'snow_cover_painter.dart';
import 'snowman_painter.dart';

/// The winter look of a level's ground (roadmap 6.2): snow on the
/// terminal's roof, clock, ledges and awning, on the fence rail and in
/// drifts at the foot of the plants, and a snowman on the lawn in place of
/// one plant. Never on the passenger zone, the station or the lot, so
/// passengers and buses keep their colors. Drawn after the light of the
/// hour, in a light of its own, so the snow stays bright.
final class WeatherDetailPainter {
  const WeatherDetailPainter(this.layout);

  final SceneLayout layout;

  /// The plant that makes room for the snowman: the lowest one standing
  /// still, if any.
  static ScenerySpot? snowmanSpot(List<ScenerySpot> scenery) {
    ScenerySpot? best;
    for (final spot in scenery) {
      if (spot.roam != null) continue;
      if (best == null || spot.foot.dy > best.foot.dy) best = spot;
    }
    return best;
  }

  void paint(Canvas canvas, Ambience ambience, List<ScenerySpot> scenery) {
    if (ambience.weather != Weather.snow) return;
    _terminalSnow(canvas, ambience);
    final px = layout.tile / 16;
    final (left, right) = FencePainter(layout).opening;
    final y = layout.roadBottom - px;
    SnowCoverPainter(pixel: px, phase: ambience.phase)
      ..layer(canvas, 0, left, y, seed: 20)
      ..layer(canvas, right, layout.size.width, y, seed: 21);
    final snowman = snowmanSpot(scenery);
    for (final spot in scenery) {
      final foot = spot.foot + Offset(0, spot.pixel);
      if (identical(spot, snowman)) {
        SnowmanPainter(
          pixel: spot.pixel,
          phase: ambience.phase,
        ).paint(canvas, foot);
      } else {
        SnowCoverPainter(
          pixel: spot.pixel,
          phase: ambience.phase,
        ).drift(canvas, foot, 12);
      }
    }
  }

  void _terminalSnow(Canvas canvas, Ambience ambience) {
    final l = layout;
    final px = l.zoneTile / 16;
    final base = l.doorstepY;
    final width = l.size.width;
    final snow = SnowCoverPainter(pixel: px, phase: ambience.phase);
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
}
