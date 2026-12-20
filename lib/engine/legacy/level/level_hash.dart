import '../../math/rng.dart';
import 'level_spec.dart';

/// A 32-bit fingerprint of a level (FNV-1a), for the golden test that keeps
/// released levels from changing (roadmap 8.5).
final class LevelHash {
  const LevelHash();

  static const int _offset = 0x811C9DC5;
  static const int _prime = 0x01000193;

  int of(LevelSpec spec) {
    var hash = _offset;
    void add(int value) {
      for (var shift = 0; shift < 32; shift += 8) {
        hash = Rng.mul32(hash ^ ((value >>> shift) & 0xFF), _prime);
      }
    }

    for (final value in [
      spec.capacity,
      spec.maxLoopBuses,
      spec.visibleRows,
      spec.columns.length,
      spec.lanes.length,
    ]) {
      add(value);
    }
    for (final group in [...spec.columns, ...spec.lanes]) {
      add(group.length);
      for (final color in group) {
        add(color.index);
      }
    }
    return hash;
  }
}
