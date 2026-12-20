import 'package:busloop/engine/legacy/math/fixed_point.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/engine/legacy/model/column.dart';
import 'package:busloop/engine/model/passenger.dart';
import 'package:test/test.dart';

Column columnOf(List<BusColor> colors) =>
    Column(curbS: 0, passengers: [for (final c in colors) Passenger(c)]);

void main() {
  test('only the passenger at the curb can board', () {
    final column = columnOf([BusColor.red, BusColor.blue]);
    expect(column.curbPassenger?.color, BusColor.red);
  });

  test('the column falls one tile after the curb passenger leaves', () {
    final column = columnOf([BusColor.red, BusColor.blue]);
    column.takeCurbPassenger();
    expect(column.fallOffset, unitsPerTile);
    expect(column.curbPassenger, isNull, reason: 'nobody boards mid-fall');

    var ticks = 0;
    while (column.isFalling) {
      column.applyGravity(45);
      ticks++;
    }
    expect(ticks, inInclusiveRange(12, 15), reason: '≈ 0.22 s at 40 tiles/s²');
    expect(column.fallSpeed, 0);
    expect(column.curbPassenger?.color, BusColor.blue);
  });

  test('the last passenger leaving does not start a fall', () {
    final column = columnOf([BusColor.red]);
    column.takeCurbPassenger();
    expect(column.isEmpty, isTrue);
    expect(column.isFalling, isFalse);
  });
}
