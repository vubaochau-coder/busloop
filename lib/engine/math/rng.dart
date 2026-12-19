/// Deterministic random numbers (SplitMix32) for the engine.
///
/// Uses only 32-bit integer operations, with multiplications split so that
/// no intermediate value exceeds 2^53: the same seed gives the same numbers
/// on the Dart VM and on the web. `dart:math` `Random` is not used because
/// its algorithm is not guaranteed to stay the same (roadmap 3.4).
final class Rng {
  Rng(int seed) : _state = seed & _mask;

  static const int _mask = 0xFFFFFFFF;

  int _state;

  /// The next number in `[0, 2^32)`.
  int nextUint32() {
    _state = (_state + 0x9E3779B9) & _mask;
    var z = _state;
    z = mul32(z ^ (z >>> 16), 0x85EBCA6B);
    z = mul32(z ^ (z >>> 13), 0xC2B2AE35);
    return (z ^ (z >>> 16)) & _mask;
  }

  /// A uniform number in `[0, bound)`, without modulo bias.
  int nextInt(int bound) {
    if (bound <= 0 || bound > 0x100000000) {
      throw RangeError.range(bound, 1, 0x100000000, 'bound');
    }
    final limit = 0x100000000 ~/ bound * bound;
    while (true) {
      final value = nextUint32();
      if (value < limit) return value % bound;
    }
  }

  /// Shuffles [list] in place (Fisher–Yates).
  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final swap = list[i];
      list[i] = list[j];
      list[j] = swap;
    }
  }

  /// `a * b` modulo 2^32 for 32-bit [a] and [b], exact on the VM and the
  /// web. Also used to mix seeds and hash levels.
  static int mul32(int a, int b) {
    final high = (a >>> 16) & 0xFFFF;
    final low = a & 0xFFFF;
    return (low * b + (((high * b) & 0xFFFF) << 16)) & _mask;
  }
}
