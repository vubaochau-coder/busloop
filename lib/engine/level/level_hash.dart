import '../math/rng.dart';
import 'level_spec.dart';

/// A 32-bit fingerprint of a level (FNV-1a), for the golden test that keeps
/// released levels from changing (roadmap 8.5).
final class LevelHash {
  const LevelHash();

  static const int _offset = 0x811C9DC5;
  static const int _prime = 0x01000193;

  int of(LevelSpec level) {
    var hash = _offset;
    void add(int value) {
      for (var shift = 0; shift < 32; shift += 8) {
        hash = Rng.mul32(hash ^ ((value >>> shift) & 0xFF), _prime);
      }
    }

    for (final value in [
      level.width,
      level.height,
      level.bayCount,
      level.seed,
      level.buses.length,
    ]) {
      add(value);
    }
    for (final bus in level.buses) {
      for (final value in [bus.id, bus.x, bus.y, bus.length]) {
        add(value);
      }
      add(bus.heading.index);
      add(bus.color.index);
      // Only hidden buses add to the hash, so levels without them keep
      // the hash they had before hidden buses existed.
      if (bus.hidden) add(0x3F);
      // Likewise for locks (roadmap 4.12).
      final lock = bus.lock;
      if (lock != null) add(0x4C00 + lock.index);
    }
    add(level.columns.length);
    for (final column in level.columns) {
      add(column.length);
      for (final color in column) {
        add(color.index);
      }
    }
    for (final spot in level.keys) {
      for (final value in [0x4B, spot.column, spot.row, spot.lock.index]) {
        add(value);
      }
    }
    // Barriers and cards only add to the hash when there are some, so
    // levels without them keep their hash (roadmap 4.12).
    for (final b in level.barriers) {
      for (final value in [0x42, b.x, b.y, b.side.index, b.lock.index]) {
        add(value);
      }
    }
    for (final spot in level.cards) {
      for (final value in [0x43, spot.column, spot.row, spot.lock.index]) {
        add(value);
      }
    }
    return hash;
  }
}
