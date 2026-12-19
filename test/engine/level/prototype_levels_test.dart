import 'package:busloop/engine/level/prototype_levels.dart';
import 'package:test/test.dart';

void main() {
  test('prototype levels follow the counting rule and depend on the seed', () {
    for (final perColor in [20, 40, 60]) {
      final spec = const PrototypeLevels().build(
        passengersPerColor: perColor,
        laneCount: 4,
        seed: 3,
      );
      expect(spec.problems(), isEmpty, reason: '$perColor per color');
      expect(spec.columns, hasLength(10));
    }
    final a = const PrototypeLevels().build(
      passengersPerColor: 40,
      laneCount: 3,
      seed: 1,
    );
    final b = const PrototypeLevels().build(
      passengersPerColor: 40,
      laneCount: 3,
      seed: 1,
    );
    expect(a.columns, b.columns);
    expect(a.lanes, b.lanes);
  });
}
