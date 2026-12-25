import 'dart:ui';

/// A puff of dust thrown up behind a race car (roadmap 10): it drifts
/// back, grows and fades. Only a picture.
final class DustPuff {
  DustPuff({
    required this.position,
    required this.velocity,
    required this.size,
  });

  /// How long a puff lasts, in seconds.
  static const double seconds = 0.55;

  Offset position;

  /// Logical pixels per second.
  final Offset velocity;

  /// Side of the puff when it starts, in logical pixels.
  final double size;

  /// Seconds since it was thrown up.
  double age = 0;

  /// From 0 (just thrown up) to 1 (gone).
  double get progress => (age / seconds).clamp(0.0, 1.0);
}
