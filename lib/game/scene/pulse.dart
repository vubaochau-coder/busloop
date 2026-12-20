/// A short effect on one bus in the lot: a shake when it is blocked, a red
/// flash on the bus in its way, a sparkle when recolored.
final class Pulse {
  Pulse({required this.busId, required this.startAt, required this.seconds});

  final int busId;
  final double startAt;
  final double seconds;

  /// From 0 to 1 at scene time [now].
  double progressAt(double now) => (now - startAt) / seconds;
}
