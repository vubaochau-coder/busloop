import 'package:busloop/engine/legacy/math/fixed_point.dart';
import 'package:test/test.dart';

void main() {
  test('converts tiles, speeds and accelerations to integer units', () {
    expect(tilesToUnits(3), 12288);
    expect(unitsPerTick(4000), 273);
    expect(unitsPerTickSquared(40000), 45);
  });

  test('quarter arc is π/2 times the radius', () {
    expect(quarterArcLength(unitsPerTile), 6434);
  });
}
