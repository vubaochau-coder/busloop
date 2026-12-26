import 'dart:math' as math;

import '../../economy/bus_skin.dart';
import '../motion/pose.dart';
import '../sprites/bus_pixels.dart';
import 'skin_trails.dart';

/// How the body of one bus moves on its way, by its skin (roadmap 10): the
/// city bus leans out of a bend and rocks back, the race car drifts, the
/// rocket lags behind its turn and hovers. A spring pulled by how fast the
/// bus turns. Only a picture: the way of the bus stays what it is.
final class BodySpring {
  /// Radians the body is turned off its way, clockwise above 0 (for the
  /// city bus: how far it leans, up to 1).
  double get swing => _swing;
  double _swing = 0;
  double _speed = 0;

  /// How far the body is off the ground, from 0 to 1.
  double get lift => _lift;
  double _lift = 0;

  /// Where a drifting race car turns about: 0 its middle, 1 its front.
  double _pivot = _drivingPivot;

  static const double _drivingPivot = 0.4;

  /// Steps of the spring in one frame: it stays steady on slow phones.
  static const int _steps = 4;

  /// A race car turned further than this off its way smokes its tires.
  static const double driftSwing = 0.1;

  /// Moves on by [dt] seconds; [turn] is how fast the bus turns (radians a
  /// second), [backing] whether it backs out of its bay and [onRoad]
  /// whether it is out of its bay.
  void advance(
    BusSkin skin,
    double dt, {
    required double turn,
    required bool backing,
    required bool onRoad,
  }) {
    final (gain, most, pull, damping) = _springOf(skin, backing);
    final want = (turn * gain).clamp(-most, most);
    final step = dt / _steps;
    for (var i = 0; i < _steps; i++) {
      final force = (want - _swing) * pull * pull - 2 * damping * pull * _speed;
      _speed += force * step;
      _swing += _speed * step;
    }
    final pivot = backing ? 0.0 : _drivingPivot;
    _pivot += (pivot - _pivot) * math.min(1, dt * 6);
    final height = skin == BusSkin.rocket && onRoad
        ? _hoverAt(turn, backing)
        : 0.0;
    _lift += (height - _lift) * math.min(1, dt * 9);
  }

  /// How far [skin] swings per radian a second, at most how far, how hard
  /// it is pulled there and how fast it comes to rest.
  static (double, double, double, double) _springOf(
    BusSkin skin,
    bool backing,
  ) => switch (skin) {
    BusSkin.city => (0.1, 1, 13, 0.22),
    BusSkin.raceCar when backing => (0.13, 0.5, 17, 0.42),
    BusSkin.raceCar => (0.03, 0.28, 17, 0.42),
    BusSkin.rocket => (backing ? -0.07 : -0.05, 0.42, 10, 0.42),
  };

  static double _hoverAt(double turn, bool backing) =>
      backing ? 1 : 0.15 + 0.6 * math.min(1, turn.abs() / 8);

  /// Where a bus of [length] with [skin] is drawn when its way puts it at
  /// [pose]; [pixel] is one sprite pixel and [seed] keeps hovering rockets
  /// from bobbing together.
  Pose bodyAt(
    Pose pose,
    BusSkin skin,
    int length,
    double pixel, {
    double now = 0,
    int seed = 0,
  }) {
    switch (skin) {
      case BusSkin.city:
        return Pose(
          SkinTrails.at(pose, -_swing * 2, 0, pixel),
          pose.angle - _swing * 0.05,
          scale: pose.scale,
        );
      case BusSkin.raceCar:
        final ahead = busPixelLength(length) / 2 * _pivot;
        final pivot = SkinTrails.at(pose, 0, -ahead, pixel);
        final angle = pose.angle + _swing;
        return Pose(
          SkinTrails.at(Pose(pivot, angle), 0, ahead, pixel),
          angle,
          scale: pose.scale,
        );
      case BusSkin.rocket:
        final bob = math.sin(now * 5 + seed) * 0.012;
        return Pose(
          pose.center,
          pose.angle + _swing,
          scale: pose.scale + _lift * (0.13 + bob),
        );
    }
  }
}
