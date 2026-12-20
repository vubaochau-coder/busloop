import 'dart:ui';

/// A pixel of a burst: when a passenger lands or a full bus leaves.
final class Particle {
  Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
  });

  Offset position;

  /// Logical pixels per second.
  Offset velocity;
  final Color color;
  final double size;

  /// From 1 down to 0.
  double life = 1;
}
