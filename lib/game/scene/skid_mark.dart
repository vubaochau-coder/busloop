import 'dart:ui';

/// A short stroke of tire rubber left on the road by a race car taking a
/// bend (roadmap 10): it stays [seconds], fading out over its last
/// [fadeSeconds]. Only a picture.
final class SkidMark {
  SkidMark(this.from, this.to, this.madeAt);

  static const double seconds = 3;
  static const double fadeSeconds = 1;

  final Offset from;
  final Offset to;

  /// Scene seconds when it was left.
  final double madeAt;

  /// How strong it is at [now]: 1 while fresh, down to 0 when gone.
  double strengthAt(double now) {
    final left = seconds - (now - madeAt);
    return (left / fadeSeconds).clamp(0.0, 1.0);
  }
}
