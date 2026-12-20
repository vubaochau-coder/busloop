import 'package:busloop/engine/legacy/level/level_spec.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:test/test.dart';

const r = BusColor.red;
const b = BusColor.blue;

void main() {
  test('passengers of each color must fill that color\'s buses exactly', () {
    const valid = LevelSpec(
      capacity: 2,
      columns: [
        [r, b],
        [b, r],
      ],
      lanes: [
        [r],
        [b],
      ],
    );
    expect(valid.problems(), isEmpty);

    const unbalanced = LevelSpec(
      capacity: 2,
      columns: [
        [r, r, r],
      ],
      lanes: [
        [r],
      ],
    );
    expect(unbalanced.problems(), ['red: 3 passengers, 2 seats']);
  });

  test('needs columns and 1 to 4 lanes', () {
    const spec = LevelSpec(columns: [], lanes: []);
    expect(spec.problems(), containsAll(['no columns', '0 lanes, need 1-4']));
  });
}
