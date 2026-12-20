import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../engine/legacy/simulation/world.dart' as sim;
import 'arena_layout.dart';
import 'effects/arena_effects.dart';
import 'painters/bus_painter.dart';
import 'painters/depot_painter.dart';
import 'painters/effects_painter.dart';
import 'painters/loop_badge_painter.dart';
import 'painters/road_painter.dart';
import 'painters/zone_painter.dart';
import 'rect_road_geometry.dart';

/// Draws one level in tile coordinates (the game scales it) and turns taps
/// on the depot into lane taps.
class ArenaComponent extends PositionComponent with TapCallbacks {
  ArenaComponent({required this.world, required this.onLaneTap})
    : geometry = RectRoadGeometry(world.layout) {
    arena = ArenaLayout(geometry, world.depot.lanes.length);
    road = RoadPainter(geometry);
    buses = BusPainter(geometry);
    depot = DepotPainter(arena, buses);
    effects = ArenaEffects(buses);
    final tiles = arena.size;
    size = Vector2(tiles.width, tiles.height);
  }

  /// Lets the depot reach down to [bottom] tiles, the bottom of the screen.
  void fillDownTo(double bottom) {
    final minimum = arena.minSize.height - arena.depotTop;
    arena.depotHeight = math.max(minimum, bottom - arena.depotTop);
    size = Vector2(arena.size.width, arena.size.height);
  }

  final sim.World world;
  final void Function(int lane) onLaneTap;
  final RectRoadGeometry geometry;
  late final ArenaLayout arena;
  late final RoadPainter road;
  late final BusPainter buses;
  late final DepotPainter depot;
  late final ArenaEffects effects;

  @override
  void update(double dt) {
    super.update(dt);
    effects.update(dt, world);
  }

  @override
  void render(Canvas canvas) {
    road.paint(canvas);
    const ZonePainter().paint(canvas, world, effects.bobOf);
    depot.paint(canvas, world);
    LoopBadgePainter(arena).paint(canvas, world, effects.badgeShake);
    buses.paintActive(canvas, world, effects.squashOf);
    EffectsPainter(effects).paint(canvas, world);
  }

  @override
  void onTapDown(TapDownEvent event) {
    final point = event.localPosition;
    final lane = arena.laneAt(Offset(point.x, point.y));
    if (lane != null) onLaneTap(lane);
  }
}
