import 'dart:ui';

import '../ambience/ambience.dart';
import '../ambience/weather.dart';
import '../layout/scene_layout.dart';
import '../scene/scenery_spot.dart';
import 'fence_painter.dart';
import 'garland_painter.dart';
import 'gift_pile_painter.dart';
import '../scene/holiday_prop.dart';
import 'snow_cover_painter.dart';
import 'lit_sprite_painter.dart';
import '../ambience/day_phase.dart';
import '../sprites/holiday_pixels.dart';
import '../sprites/snowman_pixels.dart';

/// The winter and Christmas look of a level's ground (roadmap 6.2): snow
/// on the terminal's roof, clock, ledges and awning, on the fence rail and
/// in drifts at the foot of the plants; at Christmas, garlands along the
/// awning and the fence, and snowmen, trees and presents on the lawn in
/// place of every other plant. Never on the passenger zone, the station or the lot, so
/// passengers and buses keep their colors. Drawn after the light of the
/// hour, in a light of its own, so the snow stays bright.
final class WeatherDetailPainter {
  WeatherDetailPainter(this.layout, this.ambience, List<ScenerySpot> scenery)
    : _scenery = scenery {
    if (!ambience.holiday) return;
    final kinds = [
      if (_snow) HolidayProp.snowman,
      HolidayProp.tree,
      HolidayProp.gifts,
    ];
    final still = [
      for (final spot in scenery)
        if (spot.roam == null) spot,
    ];
    for (var i = 0; i < still.length; i += 2) {
      _props[still[i]] = kinds[i ~/ 2 % kinds.length];
    }
  }

  final SceneLayout layout;
  final Ambience ambience;
  final List<ScenerySpot> _scenery;

  /// Every other plant standing still makes room for a prop, in turn a
  /// snowman (when it snows), a tree and a pile of presents.
  final Map<ScenerySpot, HolidayProp> _props = Map.identity();

  bool get _snow => ambience.weather == Weather.snow;

  /// The prop standing in [spot]'s place, if any: then the plant is not
  /// drawn.
  HolidayProp? propAt(ScenerySpot spot) => _props[spot];

  /// Whether a prop stands in [spot]'s place.
  bool replaces(ScenerySpot spot) => _props.containsKey(spot);

  void paint(Canvas canvas, double clock) {
    final phase = ambience.phase;
    if (_snow) _snowCover(canvas);
    if (ambience.holiday) _garlands(canvas, clock);
    for (final spot in _scenery) {
      final foot = spot.foot + Offset(0, spot.pixel);
      final p = spot.pixel * 1.25;
      switch (_props[spot]) {
        case HolidayProp.snowman:
          LitSpritePainter(
            snowmanPixels,
            snowmanColors,
            pixel: p,
            phase: phase,
          ).paintOn(canvas, foot);
        case HolidayProp.tree:
          LitSpritePainter(
            christmasTreePixels,
            holidayColors,
            pixel: p,
            phase: phase,
            glow: phase == DayPhase.night ? const {'y', 'r', 'o'} : const {},
          ).paintOn(canvas, foot);
          GiftPilePainter(pixel: p, phase: phase).paint(canvas, foot);
        case HolidayProp.gifts:
          GiftPilePainter(pixel: p, phase: phase).paint(canvas, foot);
        case null:
          if (_snow) {
            SnowCoverPainter(
              pixel: spot.pixel,
              phase: phase,
            ).drift(canvas, foot, 12);
          }
      }
    }
  }

  void _snowCover(Canvas canvas) {
    _terminalSnow(canvas);
    final px = layout.tile / 16;
    final (left, right) = FencePainter(layout).opening;
    final y = layout.roadBottom - px;
    SnowCoverPainter(pixel: px, phase: ambience.phase)
      ..layer(canvas, 0, left, y, seed: 20)
      ..layer(canvas, right, layout.size.width, y, seed: 21);
  }

  /// Lights along the terminal's awning and the fence rail.
  void _garlands(Canvas canvas, double clock) {
    final l = layout;
    final zone = GarlandPainter(pixel: l.zoneTile / 16, phase: ambience.phase);
    final awning = l.doorstepY - 21 * l.zoneTile / 16;
    zone.paint(canvas, 0, l.size.width, awning, clock);
    final px = l.tile / 16;
    final fence = GarlandPainter(pixel: px, phase: ambience.phase);
    final (left, right) = FencePainter(l).opening;
    final y = l.roadBottom - (_snow ? 2 : 1) * px;
    fence
      ..paint(canvas, 0, left, y, clock)
      ..paint(canvas, right, l.size.width, y, clock);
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
