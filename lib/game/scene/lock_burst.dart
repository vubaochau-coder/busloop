import 'dart:ui';

import '../../engine/model/lock_kind.dart';

/// A lock springing open over its bus once the key arrives (roadmap 4.12):
/// it pops up and fades.
final class LockBurst {
  LockBurst({required this.lock, required this.at, required this.startAt});

  static const double seconds = 0.7;

  final LockKind lock;

  /// Where the lock hung on the bus.
  final Offset at;
  final double startAt;

  /// From 0 to 1 at scene time [now].
  double progressAt(double now) => (now - startAt) / seconds;
}
