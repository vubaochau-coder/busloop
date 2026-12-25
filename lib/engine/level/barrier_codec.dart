import '../model/barrier.dart';
import '../model/heading.dart';
import '../model/lock_kind.dart';

/// A barrier as JSON (roadmap 4.12, 8.5).
abstract final class BarrierCodec {
  static Map<String, Object?> toJson(Barrier barrier) => {
    'x': barrier.x,
    'y': barrier.y,
    'side': barrier.side.name,
    'lock': barrier.lock.name,
  };

  static Barrier fromJson(Map<String, dynamic> json) => Barrier(
    x: json['x'] as int,
    y: json['y'] as int,
    side: Heading.values.byName(json['side'] as String),
    lock: LockKind.values.byName(json['lock'] as String),
  );
}
