/// Easing curves of the bus motion (roadmap 4.8).
abstract final class Easing {
  /// Speeds up, then brakes: quadratic ease-in-out on `[0, 1]`.
  static double inOut(double k) {
    final t = k.clamp(0.0, 1.0);
    return t < 0.5 ? 2 * t * t : 1 - 2 * (1 - t) * (1 - t);
  }
}
