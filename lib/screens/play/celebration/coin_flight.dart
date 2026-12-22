import 'dart:ui';

/// A coin flying from the win sheet into the wallet on the HUD, carrying
/// [amount] of the coins won.
final class CoinFlight {
  CoinFlight({
    required this.from,
    required this.to,
    required this.startAt,
    required this.amount,
  });

  /// Seconds in the air.
  static const double seconds = 0.62;

  final Offset from;
  final Offset to;

  /// Seconds since the celebration began when it takes off.
  final double startAt;
  final int amount;

  bool landed = false;

  /// Share of the flight done at [now], from 0 to 1.
  double progressAt(double now) => ((now - startAt) / seconds).clamp(0.0, 1.0);

  /// Whether it is in the air at [now].
  bool flyingAt(double now) => now >= startAt && !landed;

  /// Where it is at [now]: it rises a little, then swoops into the
  /// wallet, faster and faster.
  Offset positionAt(double now) {
    final k = progressAt(now);
    final t = k * k * (3 - 2 * k) * 0.4 + k * k * 0.6;
    final lift = (to.dy - from.dy).abs() * 0.15 + 40;
    final control = Offset(from.dx + (to.dx - from.dx) * 0.2, from.dy - lift);
    final a = Offset.lerp(from, control, t)!;
    final b = Offset.lerp(control, to, t)!;
    return Offset.lerp(a, b, t)!;
  }

  /// Bigger at take-off, smaller as it reaches the wallet.
  double scaleAt(double now) => 1.25 - 0.45 * progressAt(now);
}
