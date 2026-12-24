import 'dart:math' as math;
import 'dart:ui';

import '../bus_palette.dart';
import 'floating_text.dart';
import 'hop.dart';
import 'particle.dart';
import 'pop.dart';
import 'pulse.dart';
import 'unlock.dart';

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

  /// Buses squashing and springing back: tapped, parked, taking a
  /// passenger.
  final List<Pulse> bounces = [];

  /// Rings where passengers land.
  final List<Pop> pops = [];

  /// Bay places breaking open.
  final List<Unlock> unlocks = [];

  /// Gray of a locked plate and of its pieces, and gold sparks.
  static const Color plate = Color(0xFF3F434B);
  static const Color piece = Color(0xFF9BA1AB);
  static const Color gold = Color(0xFFF2C94C);

  /// How far a bounce squashes a bus at its strongest: a share of its
  /// size.
  static const double squashDepth = 0.16;

  /// When the station last refused a bus (its border flashes).
  double stationAlarmAt = -10;

  void blocked(int busId, int blockerId, double now) {
    shakes.add(Pulse(busId: busId, startAt: now, seconds: 0.38));
    flashes.add(Pulse(busId: blockerId, startAt: now, seconds: 0.56));
  }

  /// A locked bus shakes in place (roadmap 4.12).
  void locked(int busId, double now) =>
      shakes.add(Pulse(busId: busId, startAt: now, seconds: 0.38));

  /// [busId] squashes and springs back; [strength] 1 for a tap.
  void bounce(
    int busId,
    double now, {
    double strength = 1,
    double seconds = 0.32,
  }) => bounces.add(
    Pulse(busId: busId, startAt: now, seconds: seconds, strength: strength),
  );

  void pop(Offset at, Color color, double size, double now) =>
      pops.add(Pop(position: at, color: color, size: size, startAt: now));

  /// How much [busId] is squashed at [now]: above 0 it is wider and
  /// shorter, below 0 longer and thinner, 0 at rest.
  double squashOf(int busId, double now) {
    var squash = 0.0;
    for (final pulse in bounces) {
      final k = pulse.progressAt(now);
      if (pulse.busId != busId || k < 0 || k >= 1) continue;
      squash += math.sin(k * math.pi * 3) * (1 - k) * pulse.strength;
    }
    return squash.clamp(-1.0, 1.0) * squashDepth;
  }

  /// The passenger of [hop] landed on its bus at [at]: a pop of its
  /// color, a few pixels and a small squash; [tile] sizes them.
  void landed(Hop hop, Offset at, double tile, double now) {
    pop(at, hop.color.fill, tile * 0.55, now);
    burst(at, const Color(0xFFFFF3D6), 3, tile * 2);
    bounce(hop.bus.bus.id, now, strength: 0.45, seconds: 0.22);
  }

  /// [busId] settled in its bay: a softer squash than a tap.
  void parked(int busId, double now) =>
      bounce(busId, now, strength: 0.6, seconds: 0.3);

  void sparkle(int busId, double now) =>
      sparkles.add(Pulse(busId: busId, startAt: now, seconds: 0.6));

  /// The locked bay place [frame] breaks open; [speed] sizes the burst.
  void unlock(Rect frame, double now, double speed) =>
      unlocks.add(Unlock(frame: frame, startAt: now, speed: speed));

  /// The plate of [unlock] bursts: gray pieces, gold sparks, a ring.
  void _burst(Unlock unlock, double now) {
    final at = unlock.frame.center;
    unlock.burst = true;
    burst(at, piece, 16, unlock.speed);
    burst(at, gold, 14, unlock.speed * 1.3);
    pop(at, gold, unlock.frame.longestSide * 0.55, now);
  }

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

  /// A bus at [at] filled up: "FULL!", or [text] in gold for a [combo],
  /// and a burst of its [color] at [speed].
  void full(
    String text,
    Offset at,
    double now,
    Color color,
    double speed, {
    required bool combo,
  }) {
    say(
      text,
      at,
      now,
      color: combo ? const Color(0xFFFFE36B) : const Color(0xFFFFFFFF),
      fontSize: combo ? 18 : 15,
    );
    burst(at, color, 18, speed);
  }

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
    for (final unlock in unlocks) {
      final k = unlock.progressAt(now);
      if (!unlock.burst && k >= Unlock.burstShare) _burst(unlock, now);
    }
    unlocks.removeWhere((unlock) => unlock.progressAt(now) >= 1);
    texts.removeWhere((text) => now - text.startAt > FloatingText.seconds);
    for (final list in [shakes, flashes, sparkles, bounces]) {
      list.removeWhere((pulse) => pulse.progressAt(now) >= 1);
    }
    pops.removeWhere((pop) => pop.progressAt(now) >= 1);
  }

  void clear() {
    particles.clear();
    texts.clear();
    shakes.clear();
    flashes.clear();
    sparkles.clear();
    bounces.clear();
    pops.clear();
    unlocks.clear();
    stationAlarmAt = -10;
  }
}
