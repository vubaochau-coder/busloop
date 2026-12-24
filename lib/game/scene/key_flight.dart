import 'dart:math' as math;
import 'dart:ui';

import '../../engine/model/lock_kind.dart';

/// A key flying in an arc from the bus its holder got on to the lock it
/// opens (roadmap 4.12).
final class KeyFlight {
  KeyFlight({
    required this.lock,
    required this.busId,
    required this.from,
    required this.to,
    required this.startAt,
  });

  static const double seconds = 0.55;

  final LockKind lock;

  /// The locked bus in the lot.
  final int busId;
  final Offset from;
  final Offset to;
  final double startAt;

  /// From 0 to 1 at scene time [now].
  double progressAt(double now) => (now - startAt) / seconds;

  /// Where the key is at scene time [now]: on a line from [from] to [to],
  /// lifted by an arc [height] high at its middle.
  Offset positionAt(double now, double height) {
    final k = progressAt(now).clamp(0.0, 1.0);
    final eased = 1 - (1 - k) * (1 - k);
    return Offset.lerp(from, to, eased)! -
        Offset(0, math.sin(eased * math.pi) * height);
  }
}
