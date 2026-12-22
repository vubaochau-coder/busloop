/// A short effect on one bus: a shake when it is blocked, a red flash on
/// the bus in its way, a sparkle when recolored, a squash when it is tapped,
/// parks or takes a passenger.
final class Pulse {
  Pulse({
    required this.busId,
    required this.startAt,
    required this.seconds,
    this.strength = 1,
  });

  final int busId;
  final double startAt;
  final double seconds;

  /// How strong it shows: 1 for a tap, smaller for a landing passenger.
  final double strength;

  /// From 0 to 1 at scene time [now].
  double progressAt(double now) => (now - startAt) / seconds;
}
