import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';

import '../economy/bus_skin.dart';
import '../engine/model/bus.dart';
import 'lot_game.dart';
import 'motion/pose.dart';
import 'ambience/weather.dart';
import 'painters/barrier_painter.dart';
import 'painters/bus_sprite_painter.dart';
import 'painters/effects_painter.dart';
import 'painters/lock_painter.dart';
import 'painters/unlock_painter.dart';
import 'painters/ground_painter.dart';
import 'painters/passenger_painter.dart';
import 'painters/signal_lamp_painter.dart';
import 'painters/skin_light_painter.dart';
import 'painters/skin_trail_painter.dart';
import 'layout/scene_layout.dart';
import 'scene/bus_phase.dart';
import 'scene/lot_scene_status.dart';
import 'scene/scene_effects.dart';
import 'scene/lamp_planner.dart';
import 'scene/scenery_planner.dart';
import 'scene/scenery_spot.dart';
import 'scene/skin_trails.dart';
import 'scene/turn_signals.dart';
import 'scene/visual_bus.dart';

/// Draws the level in logical pixels and turns taps into lot tiles.
class LotComponent extends PositionComponent
    with TapCallbacks, HasGameReference<LotGame> {
  LotComponent();

  static const _flash = Color(0xFFFF4B3E);
  static const _sparkle = Color(0xFFFFFFFF);
  static const _pick = Color(0xFFF2C94C);

  SceneLayout? _sceneryLayout;
  List<ScenerySpot> _scenery = const [];
  List<({Offset at, double pixel})> _lamps = const [];

  /// The scenery and street lamps of [layout], planned once per layout.
  List<ScenerySpot> _sceneryOf(SceneLayout layout) {
    if (!identical(layout, _sceneryLayout)) {
      _sceneryLayout = layout;
      _scenery = SceneryPlanner(layout).plan();
      _lamps = LampPlanner(layout).plan();
    }
    return _scenery;
  }

  @override
  bool containsLocalPoint(Vector2 point) => true;

  @override
  void render(Canvas canvas) {
    final layout = game.layout;
    if (layout == null) return;
    final scene = game.scene;
    final buses = BusSpritePainter(layout.busTile, skin: game.skinOf());
    GroundPainter(layout).paint(
      canvas,
      game.stationLook,
      _bayLine(),
      clock: scene.clock,
      scenery: _sceneryOf(layout),
      lamps: _lamps,
      ambience: game.ambience,
    );
    final trails = SkinTrailPainter(
      layout.busTile / 16,
      phase: game.ambience.phase,
    )..paintMarks(canvas, scene.trails, scene.clock);
    UnlockPainter(layout.busTile).paint(canvas, scene.effects, scene.clock);
    BarrierPainter.of(
      layout,
    ).paint(canvas, layout, scene.barriers, scene.clock);
    // On the ground, under the buses in the lot, so that no light tints
    // another bus's color.
    trails.paintDust(canvas, scene.trails);
    _lights(canvas, layout.busTile / 16);
    for (final bus in game.board.lot.buses) {
      _lotBus(canvas, buses, bus);
    }
    final effects = scene.effects;
    for (final waiting in scene.waiting) {
      buses.paint(
        canvas,
        waiting.from,
        waiting.bus.color,
        waiting.bus.length,
        waiting.bus.capacity,
        arrow: true,
        squash: effects.squashOf(waiting.bus.id, scene.clock),
      );
    }
    final passengers = PassengerPainter(
      layout,
      winter: game.ambience.weather == Weather.snow,
      holiday: game.ambience.holiday,
      skin: game.passengerSkinOf(),
    )..paintColumns(canvas, scene);
    for (final phase in [
      BusPhase.parked,
      BusPhase.atGate,
      BusPhase.driving,
      BusPhase.entering,
      BusPhase.leaving,
      BusPhase.lifting,
    ]) {
      for (final bus in scene.buses.where((bus) => bus.phase == phase)) {
        final left = phase == BusPhase.leaving
            ? 0
            : bus.bus.capacity - bus.seats;
        final body = scene.sway.bodyOf(scene, bus, game.skinOf());
        buses.paint(
          canvas,
          body,
          bus.bus.color,
          bus.bus.length,
          left,
          squash: effects.squashOf(bus.bus.id, scene.clock),
        );
        _signals(canvas, bus, body);
      }
    }
    passengers.paintHops(canvas, scene);
    LockPainter(layout.busTile).paintMoving(canvas, scene.locks, scene.clock);
    BarrierPainter.of(layout).paintFlights(canvas, scene.barriers, scene.clock);
    const EffectsPainter().paint(canvas, scene.effects, scene.clock);
  }

  /// Headlights and flames of the buses tapped and on the road (roadmap 10).
  void _lights(Canvas canvas, double pixel) {
    final scene = game.scene;
    final skin = game.skinOf();
    if (!game.effectsOf() || !SkinLightPainter.lights(skin)) return;
    final painter = SkinLightPainter(pixel, phase: game.ambience.phase);
    for (final bus in scene.buses) {
      final waiting = bus.phase == BusPhase.waiting && !bus.craned;
      if (!waiting && !SkinTrails.onRoad(bus.phase)) continue;
      painter.paint(
        canvas,
        waiting ? bus.from : scene.sway.bodyOf(scene, bus, skin),
        bus.bus.length,
        skin,
        scene.clock,
        idle: !SkinTrails.thrusting(bus, scene.clock),
        seed: bus.bus.id,
        turn: scene.turnOf(bus),
        backing: SkinTrails.backing(bus, scene.clock),
      );
    }
  }

  /// Turn signals and reversing lights of the city bus [bus], over it.
  void _signals(Canvas canvas, VisualBus bus, Pose body) {
    if (!game.effectsOf() || game.skinOf() != BusSkin.city) return;
    final layout = game.layout!;
    SignalLampPainter(layout.busTile / 16).paint(
      canvas,
      body,
      bus.bus.length,
      game.scene.clock,
      side: TurnSignals.of(bus, layout.tile),
      backing: SkinTrails.backing(bus, game.scene.clock),
    );
  }

  void _lotBus(Canvas canvas, BusSpritePainter painter, Bus bus) {
    final scene = game.scene;
    final effects = scene.effects;
    final now = scene.clock;
    var pose = scene.planner.lotPose(bus);
    final shake = SceneEffects.activeOf(effects.shakes, bus.id, now);
    if (shake != null) {
      final k = shake.progressAt(now);
      final swing = math.sin(k * math.pi * 3) * (1 - k);
      final push = swing * game.layout!.tile * 0.15;
      final step = Offset(bus.heading.dx.toDouble(), bus.heading.dy.toDouble());
      // Bumps towards its front and rocks side to side.
      final rock = math.sin(k * math.pi * 5) * (1 - k) * 0.12;
      pose = Pose(pose.center + step * push, pose.angle + rock);
    }
    Color? outline;
    final flash = SceneEffects.activeOf(effects.flashes, bus.id, now);
    if (flash != null && (flash.progressAt(now) * 6).floor().isEven) {
      outline = _flash;
    }
    final sparkle = SceneEffects.activeOf(effects.sparkles, bus.id, now);
    if (sparkle != null && (sparkle.progressAt(now) * 4).floor().isEven) {
      outline = _sparkle;
    }
    if (game.isPicking && (now * 3).floor().isEven) outline ??= _pick;
    final lock = scene.locks.shown[bus.id];
    painter.paint(
      canvas,
      pose,
      bus.color,
      bus.length,
      lock == null ? bus.capacity : 0,
      arrow: true,
      outline: outline,
      squash: effects.squashOf(bus.id, now),
      hidden: scene.hidden.isHidden(bus, game.board.lot, now),
    );
    if (lock != null) {
      LockPainter(game.layout!.busTile).paintOnBus(
        canvas,
        pose,
        bus.length,
        lock,
        scene.locks.nudgeOf(lock, now),
      );
    }
  }

  /// Bay lines: yellow, orange with one bay left, flashing red when full
  /// or when a bus was just refused (roadmap 4.5).
  Color _bayLine() {
    final station = game.board.station;
    final free = station.bays.where((bay) => bay == null).length;
    final now = game.scene.clock;
    final alarm = now - game.scene.effects.stationAlarmAt < 0.6;
    if (free == 0 || alarm) {
      return (now * 4).floor().isEven
          ? const Color(0xFFFF5A4E)
          : const Color(0xFFB8322A);
    }
    if (free == 1) return const Color(0xFFF39C32);
    return const Color(0xFFF2C94C);
  }

  @override
  void onTapDown(TapDownEvent event) {
    final point = event.localPosition;
    game.tapAt(Offset(point.x, point.y));
  }
}
