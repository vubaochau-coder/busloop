import 'dart:ui';

/// A ring that grows and fades where a passenger lands on a bus.
final class Pop {
  Pop({
    required this.position,
    required this.color,
    required this.size,
    required this.startAt,
  });

  static const double seconds = 0.24;

  final Offset position;
  final Color color;

  /// Half the ring's width when it ends, in logical pixels.
  final double size;
  final double startAt;

  /// From 0 to 1 at scene time [now].
  double progressAt(double now) => (now - startAt) / seconds;
}
