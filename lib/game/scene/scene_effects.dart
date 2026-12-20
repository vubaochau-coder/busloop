import 'dart:math' as math;
import 'dart:ui';

import 'floating_text.dart';
import 'particle.dart';
import 'pulse.dart';

/// Short-lived effects of the scene (roadmap 4.8). Only pictures: they never
/// change the game.
final class SceneEffects {
  SceneEffects({math.Random? random}) : _random = random ?? math.Random();

  final math.Random _random;

  final List<Particle> particles = [];
  final List<FloatingText> texts = [];

  /// A blocked bus shaking towards its front.
  final List<Pulse> shakes = [];

  /// The bus in the way, flashing red.
  final List<Pulse> flashes = [];

  /// Buses just recolored.
  final List<Pulse> sparkles = [];

  /// When the station last refused a bus (its border flashes).
  double stationAlarmAt = -10;

  void blocked(int busId, int blockerId, double now) {
    shakes.add(Pulse(busId: busId, startAt: now, seconds: 0.38));
    flashes.add(Pulse(busId: blockerId, startAt: now, seconds: 0.56));
  }

  void sparkle(int busId, double now) =>
      sparkles.add(Pulse(busId: busId, startAt: now, seconds: 0.6));

  void say(
    String text,
    Offset position,
    double now, {
    Color color = const Color(0xFFFFFFFF),
    double fontSize = 15,
  }) => texts.add(
    FloatingText(
      text: text,
      position: position,
      color: color,
      fontSize: fontSize,
      startAt: now,
    ),
  );

  /// [count] pixels of [color] flying out of [at]; [speed] in logical
  /// pixels per second.
  void burst(Offset at, Color color, int count, double speed) {
    for (var i = 0; i < count; i++) {
      final angle = _random.nextDouble() * 2 * math.pi;
      final v = speed * (0.3 + _random.nextDouble());
      particles.add(
        Particle(
          position: at,
          velocity: Offset(math.cos(angle) * v, math.sin(angle) * v - speed),
          color: color,
          size: _random.nextBool() ? 3 : 4,
        ),
      );
    }
  }

  /// Pulse of [busId] in [list] running at [now], if any.
  static Pulse? activeOf(List<Pulse> list, int busId, double now) {
    for (final pulse in list) {
      final k = pulse.progressAt(now);
      if (pulse.busId == busId && k >= 0 && k < 1) return pulse;
    }
    return null;
  }

  void update(double dt, double now, double gravity) {
    for (final particle in particles) {
      particle
        ..position += particle.velocity * dt
        ..velocity += Offset(0, gravity * dt)
        ..life -= dt * 1.6;
    }
    particles.removeWhere((particle) => particle.life <= 0);
    texts.removeWhere((text) => now - text.startAt > FloatingText.seconds);
    for (final list in [shakes, flashes, sparkles]) {
      list.removeWhere((pulse) => pulse.progressAt(now) >= 1);
    }
  }

  void clear() {
    particles.clear();
    texts.clear();
    shakes.clear();
    flashes.clear();
    sparkles.clear();
    stationAlarmAt = -10;
  }
}
