import 'dart:math' as math;
import 'dart:ui';

import '../../economy/bus_skin.dart';
import '../motion/pose.dart';
import '../motion/route_planner.dart';
import '../sprites/bus_pixels.dart';
import 'bus_phase.dart';
import 'dust_puff.dart';
import 'lot_scene.dart';
import 'skid_mark.dart';
import 'visual_bus.dart';

/// What a race car leaves behind on the road (roadmap 10): dust behind it
/// while it drives, and tire marks on the bends that fade after
/// [SkidMark.seconds]. Other skins leave nothing here; their lights and
/// flames are drawn from the bus's pose alone. Only pictures: they never
/// change the game.
final class SkinTrails {
  SkinTrails({math.Random? random}) : _random = random ?? math.Random();

  final math.Random _random;

  final List<DustPuff> puffs = [];
  final List<SkidMark> marks = [];

  /// Where each bus was drawn last frame, by bus id.
  final Map<int, Pose> _last = {};

  /// Seconds of driving since each bus last threw up dust.
  final Map<int, double> _sinceDust = {};

  /// Seconds since the tires of each bus last smoked.
  final Map<int, double> _sinceSmoke = {};

  /// Turning faster than this (radians a second) leaves tire marks.
  static const double skidTurnRate = 1.6;

  /// Seconds between two puffs of a race car.
  static const double dustGap = 0.035;

  /// Seconds between two puffs of each rear tire in a drift.
  static const double smokeGap = 0.03;

  /// At most this many marks stay: the oldest go first.
  static const int maxMarks = 600;

  /// Wheels of the race car, sprite pixels across from the middle. Tire
  /// marks follow the middle of the bus, which keeps to its way: the back
  /// of a long bus swings wide and would leave crossing marks.
  static const double wheelSide = 6;

  /// Whether a bus in [phase] is out on the road, its lights on.
  static bool onRoad(BusPhase phase) =>
      phase == BusPhase.driving ||
      phase == BusPhase.atGate ||
      phase == BusPhase.entering ||
      phase == BusPhase.leaving;

  /// Whether [bus] drives forwards at scene time [now]: not standing, nor
  /// backing out of its bay.
  static bool thrusting(VisualBus bus, double now) => switch (bus.phase) {
    BusPhase.driving || BusPhase.entering => bus.speed >= 1,
    BusPhase.leaving =>
      bus.elapsed(now) >= RoutePlanner.leaveSeconds * RoutePlanner.backingShare,
    _ => false,
  };

  /// Whether [bus] backs out of its bay at scene time [now].
  static bool backing(VisualBus bus, double now) =>
      bus.phase == BusPhase.leaving && !thrusting(bus, now);

  /// The point [x], [y] sprite pixels from the middle of a bus at [pose]
  /// ([y] towards the back), on screen; [pixel] is one sprite pixel.
  static Offset at(Pose pose, double x, double y, double pixel) {
    final cos = math.cos(pose.angle);
    final sin = math.sin(pose.angle);
    return pose.center + Offset(x * cos - y * sin, x * sin + y * cos) * pixel;
  }

  void update(LotScene scene, BusSkin skin, double dt) {
    final now = scene.clock;
    final pixel = scene.planner.layout.busTile / 16;
    final seen = <int>{};
    if (skin == BusSkin.raceCar) {
      for (final bus in scene.buses.where((bus) => onRoad(bus.phase))) {
        seen.add(bus.bus.id);
        race(
          bus.bus.id,
          bus.bus.length,
          scene.poseOf(bus),
          pixel,
          dt,
          now,
          dusty: thrusting(bus, now),
        );
        if (scene.sway.drifting(bus)) {
          final body = scene.sway.bodyOf(scene, bus, skin);
          smoke(bus.bus.id, bus.bus.length, body, pixel, dt);
        }
      }
    }
    _last.removeWhere((id, _) => !seen.contains(id));
    _sinceDust.removeWhere((id, _) => !seen.contains(id));
    _sinceSmoke.removeWhere((id, _) => !seen.contains(id));
    fade(dt, now);
  }

  /// Moves the dust and drops what is gone at [now], [dt] seconds later.
  void fade(double dt, double now) {
    for (final puff in puffs) {
      puff
        ..age += dt
        ..position += puff.velocity * dt;
    }
    puffs.removeWhere((puff) => puff.age >= DustPuff.seconds);
    marks.removeWhere((mark) => mark.strengthAt(now) <= 0);
    if (marks.length > maxMarks) marks.removeRange(0, marks.length - maxMarks);
  }

  /// What race car [id] of [length] leaves on its way to [pose]; [dusty]
  /// while it drives forwards.
  void race(
    int id,
    int length,
    Pose pose,
    double pixel,
    double dt,
    double now, {
    bool dusty = true,
  }) {
    final last = _last[id];
    _last[id] = pose;
    if (last == null || dt <= 0) return;
    final moved = (pose.center - last.center).distance;
    if (moved < pixel * 0.05) return;
    if (last.turnTo(pose).abs() / dt > skidTurnRate) {
      for (final side in [-wheelSide, wheelSide]) {
        marks.add(
          SkidMark(at(last, side, 0, pixel), at(pose, side, 0, pixel), now),
        );
      }
    }
    if (!dusty) return;
    final since = (_sinceDust[id] ?? dustGap) + dt;
    _sinceDust[id] = since;
    if (since >= dustGap) {
      _sinceDust[id] = 0;
      for (final side in [-1.0, 1.0]) {
        _dust(length, pose, side, pixel, moved / dt);
      }
    }
  }

  /// A puff behind the rear wheel of [bus] on [side] (-1 left, 1 right),
  /// thrown back at a share of its [speed].
  void _dust(int length, Pose pose, double side, double pixel, double speed) {
    final tail = busPixelLength(length) / 2;
    final from = at(pose, side * (3 + _random.nextDouble() * 3), tail, pixel);
    final behind = at(pose, 0, 1, 1) - pose.center;
    final drift = Offset(
      (_random.nextDouble() - 0.5) * speed * 0.3,
      (_random.nextDouble() - 0.5) * speed * 0.3,
    );
    puffs.add(
      DustPuff(
        position: from,
        velocity: behind * speed * 0.25 + drift,
        size: pixel * (1 + _random.nextInt(2)),
      ),
    );
  }

  /// Smoke of the rear tires of race car [id], drawn at [body] in a drift.
  void smoke(int id, int length, Pose body, double pixel, double dt) {
    final since = (_sinceSmoke[id] ?? smokeGap) + dt;
    _sinceSmoke[id] = since;
    if (since < smokeGap) return;
    _sinceSmoke[id] = 0;
    final axle = busPixelLength(length) / 2 - 6;
    for (final side in [-wheelSide, wheelSide]) {
      final y = axle + _random.nextDouble() * 4;
      puffs.add(
        DustPuff(
          position: at(body, side, y, pixel),
          velocity:
              Offset(_random.nextDouble() - 0.5, _random.nextDouble() - 0.5) *
              pixel *
              15,
          size: pixel * (2 + _random.nextInt(2)),
        ),
      );
    }
  }

  void clear() {
    puffs.clear();
    marks.clear();
    _last.clear();
    _sinceDust.clear();
    _sinceSmoke.clear();
  }
}
