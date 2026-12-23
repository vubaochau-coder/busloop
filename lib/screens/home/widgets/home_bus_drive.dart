import 'dart:math' as math;

/// How the buses on one side of the home screen's road drive (roadmap 5):
/// each at its own pace, now a little faster, now a little slower, the
/// gaps between them uneven and changing, yet never closer than [minGap]
/// and never going backwards, so that no bus runs into or through another.
///
/// Everything is in sprite pixels and seconds; a bus's run is how far its
/// middle has come along the road, counted over and over a round of
/// [span] pixels (the screen and the room to come in and go out).
final class HomeBusDrive {
  const HomeBusDrive({
    required this.lengths,
    required this.speed,
    required this.shares,
    required this.paces,
  });

  /// Length of each bus in pixels, the leader first, each next one behind.
  final List<int> lengths;

  /// Mean speed, in pixels per second.
  final double speed;

  /// How the free road is shared out: the gap behind each bus (one share
  /// per bus, like [paces]).
  final List<double> shares;

  /// For each bus, two rates (in radians per second) and a phase of its
  /// slow swing ahead of and behind its mean place.
  final List<(double, double, double)> paces;

  /// Closest that two buses ever come, bumper to bumper.
  static const double minGap = 6;

  /// Largest swing ahead of or behind a mean place.
  static const double maxSwing = 24;

  /// Where the middle of each bus is at [time], in pixels driven since the
  /// start: grows forever, so that the wheels can turn with it; take it
  /// modulo [span] to place the bus on the screen.
  List<double> runs(double span, double time) {
    final swing = _swing(span);
    final runs = <double>[];
    var place = 0.0;
    for (var i = 0; i < lengths.length; i++) {
      if (i > 0) {
        place -= lengths[i - 1] / 2 + _gap(span, i - 1) + lengths[i] / 2;
      }
      final (slow, fast, phase) = paces[i];
      final sway =
          0.6 * math.sin(slow * time + phase) +
          0.4 * math.sin(fast * time + 2 * phase);
      runs.add(span + place + speed * time + swing * sway);
    }
    return runs;
  }

  /// The free road behind bus [i] when every bus is at its mean place.
  double _gap(double span, int i) {
    final free = span - lengths.fold(0, (sum, long) => sum + long);
    return free * shares[i] / shares.fold(0.0, (sum, share) => sum + share);
  }

  /// How far each bus swings: two neighbors swinging toward each other
  /// still keep [minGap]; and no bus ever stops or backs up.
  double _swing(double span) {
    var swing = maxSwing;
    for (var i = 0; i < lengths.length; i++) {
      swing = math.min(swing, (_gap(span, i) - minGap) / 2);
      final (slow, fast, _) = paces[i];
      swing = math.min(swing, 0.8 * speed / (0.6 * slow + 0.4 * fast));
    }
    return math.max(0, swing);
  }
}
