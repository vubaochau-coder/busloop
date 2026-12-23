import 'dart:ui';

import '../ambience/ambience.dart';
import '../ambience/weather.dart';
import '../layout/scene_layout.dart';
import '../scene/scenery_spot.dart';
import 'fence_painter.dart';
import 'gift_pile_painter.dart';
import 'snow_cover_painter.dart';
import 'lit_sprite_painter.dart';
import '../ambience/day_phase.dart';
import '../sprites/holiday_pixels.dart';
import '../sprites/snowman_pixels.dart';

/// The winter and Christmas look of a level's ground (roadmap 6.2): snow
/// on the terminal's roof, clock, ledges and awning, on the fence rail and
/// in drifts at the foot of the plants, a snowman on the lawn in place of
/// one plant; at Christmas a tree in place of another. Never on the passenger zone, the station or the lot, so
/// passengers and buses keep their colors. Drawn after the light of the
/// hour, in a light of its own, so the snow stays bright.
final class WeatherDetailPainter {
  WeatherDetailPainter(this.layout, this.ambience, List<ScenerySpot> scenery)
    : _scenery = scenery {
    final still = [
      for (final spot in scenery)
        if (spot.roam == null) spot,
    ]..sort((a, b) => b.foot.dy.compareTo(a.foot.dy));
    final props = still.iterator;
    snowman = _snow && props.moveNext() ? props.current : null;
    tree = ambience.holiday && props.moveNext() ? props.current : null;
  }

  final SceneLayout layout;
  final Ambience ambience;
  final List<ScenerySpot> _scenery;

  /// The lowest plants standing still make room for the snowman and, at
  /// Christmas, the tree.
  late final ScenerySpot? snowman;
  late final ScenerySpot? tree;

  bool get _snow => ambience.weather == Weather.snow;

  /// Whether a prop stands in [spot]'s place, so the plant is not drawn.
  bool replaces(ScenerySpot spot) =>
      identical(spot, snowman) || identical(spot, tree);

  void paint(Canvas canvas, double clock) {
    final phase = ambience.phase;
    final tree = this.tree;
    if (tree != null) {
      LitSpritePainter(
        christmasTreePixels,
        holidayColors,
        pixel: tree.pixel,
        phase: phase,
        glow: phase == DayPhase.night ? const {'y', 'r', 'o'} : const {},
      ).paintOn(canvas, tree.foot + Offset(0, tree.pixel));
      GiftPilePainter(
        pixel: tree.pixel,
        phase: phase,
      ).paint(canvas, tree.foot + Offset(0, tree.pixel));
    }
    if (!_snow) return;
    _terminalSnow(canvas);
    final px = layout.tile / 16;
    final (left, right) = FencePainter(layout).opening;
    final y = layout.roadBottom - px;
    SnowCoverPainter(pixel: px, phase: phase)
      ..layer(canvas, 0, left, y, seed: 20)
      ..layer(canvas, right, layout.size.width, y, seed: 21);
    for (final spot in _scenery) {
      if (identical(spot, this.tree)) continue;
      final foot = spot.foot + Offset(0, spot.pixel);
      if (identical(spot, snowman)) {
        LitSpritePainter(
          snowmanPixels,
          snowmanColors,
          pixel: spot.pixel,
          phase: phase,
        ).paintOn(canvas, foot);
      } else {
        SnowCoverPainter(
          pixel: spot.pixel,
          phase: phase,
        ).drift(canvas, foot, 12);
      }
    }
  }

  void _terminalSnow(Canvas canvas) {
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
