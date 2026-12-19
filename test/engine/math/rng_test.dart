import 'package:busloop/engine/math/rng.dart';
import 'package:test/test.dart';

void main() {
  test('matches the SplitMix32 reference values', () {
    final rng = Rng(12345);
    expect(
      [for (var i = 0; i < 4; i++) rng.nextUint32()],
      [1200724404, 818072533, 996137225, 2397394836],
    );
  });

  test('the same seed gives the same numbers', () {
    final a = Rng(7);
    final b = Rng(7);
    for (var i = 0; i < 100; i++) {
      expect(a.nextInt(1000), b.nextInt(1000));
    }
  });

  test('nextInt stays in range and reaches every value', () {
    final rng = Rng(1);
    final seen = <int>{};
    for (var i = 0; i < 1000; i++) {
      final value = rng.nextInt(6);
      expect(value, inInclusiveRange(0, 5));
      seen.add(value);
    }
    expect(seen, hasLength(6));
    expect(() => rng.nextInt(0), throwsRangeError);
  });

  test('shuffle keeps the elements and depends only on the seed', () {
    final a = [for (var i = 0; i < 20; i++) i];
    final b = List.of(a);
    Rng(99).shuffle(a);
    Rng(99).shuffle(b);
    expect(a, b);
    expect(a.toSet(), {for (var i = 0; i < 20; i++) i});
    expect(a, isNot([for (var i = 0; i < 20; i++) i]));
  });
}
