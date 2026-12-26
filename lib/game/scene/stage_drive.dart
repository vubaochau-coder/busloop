import 'dart:math' as math;
import 'dart:ui';

import '../../economy/bus_skin.dart';
import '../../engine/model/bus_color.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';
import 'body_spring.dart';
import 'scene_effects.dart';
import 'skin_trails.dart';
import 'stage_bus.dart';
import 'turn_signals.dart';

/// The show of a bus [skin] on the stage of the shop (roadmap 10): three
/// buses in a small lot on the left; the same one each time starts, waits
/// with its lights on as if for another bus, then drives off to the right
/// round two bends. Once it is out of sight the show starts over. Only a
/// picture.
final class StageDrive {
  StageDrive(this.skin, {this.effects = true});

  final BusSkin skin;

  /// Whether the driving effects show, as in the lot (a setting).
  final bool effects;

  final SkinTrails trails = SkinTrails();

  BodySpring _spring = BodySpring();

  /// Logical pixels per sprite pixel, and the side of a tile of the lot.
  static const double pixel = 2;
  static const double tile = 16 * pixel;

  /// The lot, in logical pixels: 4 tiles wide and only 3 high, so that
  /// the stage leaves room for the skins under it.
  static const lot = Rect.fromLTWH(12, 8, 4 * tile, 3 * tile);

  /// Height of the stage: the lot, and the road leaving its last row.
  static const double height = 112;
  static const double roadWidth = 42;

  /// The buses that stay in the lot.
  static const parked = [
    StageBus(BusColor.blue, length: 3, column: 0, row: 0, heading: 0),
    StageBus(
      BusColor.yellow,
      length: 3,
      column: 1,
      row: 0,
      heading: math.pi / 2,
    ),
  ];

  /// The bus that drives off.
  static const mover = StageBus(
    BusColor.red,
    length: 2,
    column: 2,
    row: 2,
    heading: math.pi / 2,
  );

  /// Seconds parked, then with the lights on, before driving; and with
  /// the bus out of sight before the show starts over.
  static const double restSeconds = 0.8;
  static const double waitSeconds = 1.2;
  static const double goneSeconds = 0.6;

  /// Logical pixels a second, and a second a second.
  static const double speed = 150;
  static const double acceleration = 220;

  /// The longest step of the clock: after a pause the bus goes on from
  /// where it was.
  static const double maxStep = 0.05;

  /// Seconds the stage has run, and since this show began.
  double clock = 0;
  double elapsed = 0;

  /// Seconds the mover has been out of sight.
  double _goneFor = 0;

  Size _size = Size.zero;
  PathMetric? _way;

  /// The middle of the road on a stage of [size], from the bus in the lot
  /// out past the right edge.
  static Path roadOn(Size size) {
    final start = mover.poseIn(lot, tile).center;
    final top = lot.top + tile / 2;
    final room = size.width - lot.right;
    final bend = lot.right + room * 0.45;
    final radius = math.min((start.dy - top) / 2, room * 0.3);
    final corner = Radius.circular(radius);
    return Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(bend - radius, start.dy)
      ..arcToPoint(
        Offset(bend, start.dy - radius),
        radius: corner,
        clockwise: false,
      )
      ..lineTo(bend, top + radius)
      ..arcToPoint(Offset(bend + radius, top), radius: corner)
      ..lineTo(size.width + 4 * tile, top);
  }

  void resize(Size size) {
    if (size == _size) return;
    _size = size;
    elapsed = 0;
    _spring = BodySpring();
    trails.clear();
    _way = roadOn(size).computeMetrics().firstOrNull;
  }

  /// Whether the mover has its lights on; [driving] once it moves.
  bool get started => elapsed >= restSeconds;
  bool get driving => elapsed >= restSeconds + waitSeconds;

  /// Whether the mover has left the stage.
  bool get gone =>
      pose.center.dx - busPixelLength(mover.length) / 2 * pixel > _size.width;

  /// How far the mover has driven, speeding up at first.
  double get travelled {
    final t = math.max(0.0, elapsed - restSeconds - waitSeconds);
    const ramp = speed / acceleration;
    return t < ramp ? acceleration * t * t / 2 : speed * (t - ramp / 2);
  }

  /// Where the mover is now.
  Pose get pose => _poseAt(travelled);

  /// Where the body of the mover is drawn, leaning, drifting or hovering
  /// as in the lot.
  Pose get body =>
      _spring.bodyAt(pose, skin, mover.length, pixel, now: elapsed);

  /// The side the mover signals to: -1 left, 1 right, 0 none.
  int get signal => driving ? TurnSignals.ahead(_poseAt, travelled, tile) : 0;

  /// How fast the mover turns, in radians a second, clockwise above 0.
  double get turn {
    const step = 2.0;
    final from = _poseAt(math.max(0, travelled - step));
    final to = _poseAt(travelled + step);
    return from.turnTo(to) / (2 * step) * speed;
  }

  Pose _poseAt(double travelled) {
    final way = _way;
    if (way == null || !driving) return mover.poseIn(lot, tile);
    final at = way.getTangentForOffset(math.min(travelled, way.length))!;
    return Pose(
      at.position,
      math.atan2(at.vector.dy, at.vector.dx) + math.pi / 2,
    );
  }

  /// The bounce of the mover when it starts, as when tapped in the lot.
  double get squash {
    final k = (elapsed - restSeconds) / 0.35;
    if (k < 0 || k >= 1) return 0;
    return math.sin(k * math.pi * 3) * (1 - k) * SceneEffects.squashDepth;
  }

  void advance(double seconds) {
    final dt = math.min(seconds, maxStep);
    if (_way == null || dt <= 0) return;
    clock += dt;
    elapsed += dt;
    _goneFor = gone ? _goneFor + dt : 0;
    if (_goneFor >= goneSeconds) {
      elapsed = 0;
      _goneFor = 0;
      _spring = BodySpring();
      trails.clear();
    }
    if (!effects) return;
    _spring.advance(skin, dt, turn: turn, backing: false, onRoad: driving);
    if (skin != BusSkin.raceCar) return;
    if (driving && !gone) {
      trails.race(0, mover.length, pose, pixel, dt, clock);
      if (_spring.swing.abs() > BodySpring.driftSwing) {
        trails.smoke(0, mover.length, body, pixel, dt);
      }
    }
    trails.fade(dt, clock);
  }
}
