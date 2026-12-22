import 'dart:math' as math;
import 'dart:ui';

/// A square of pixel confetti thrown up when a level is won.
final class ConfettiPiece {
  ConfettiPiece({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.spin,
  });

  Offset position;

  /// Logical pixels per second.
  Offset velocity;
  final Color color;

  /// Side in logical pixels.
  final double size;

  /// Turns a second it flips around its upright axis; the phase starts
  /// from its own spin so pieces do not flip together.
  final double spin;

  /// Seconds since it was thrown.
  double age = 0;

  /// How wide it shows while flipping, from 0 (edge on) to 1.
  double get flip => math.cos((age + 1) * spin * 2 * math.pi).abs();

  /// One step of [dt] seconds: falls under [gravity], slowed by the air
  /// so it flutters down instead of dropping.
  void step(double dt, double gravity) {
    age += dt;
    final drift = velocity.dx * (1 - dt * 1.2);
    final fall = math.min(velocity.dy + gravity * dt, gravity * 0.18);
    velocity = Offset(drift, fall);
    position += velocity * dt;
  }
}
