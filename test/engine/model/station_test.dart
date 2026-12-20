import 'package:busloop/engine/model/heading.dart';
import 'package:busloop/engine/model/parked_bus.dart';
import 'package:busloop/engine/model/station.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

void main() {
  test('anchor columns spread the bays evenly (roadmap 7)', () {
    final station = Station(bayCount: 5, columnCount: 12);
    expect(
      [for (var i = 0; i < 5; i++) station.anchorColumn(i)],
      [1, 3, 6, 8, 10],
    );
    final small = Station(bayCount: 4, columnCount: 6);
    expect([for (var i = 0; i < 4; i++) small.anchorColumn(i)], [0, 2, 3, 5]);
  });

  test('first empty bay is the leftmost one', () {
    final station = Station(bayCount: 3, columnCount: 6);
    final parked = ParkedBus(bus: bus(1, 0, 0, 2, Heading.up, red), arrival: 0);
    expect(station.firstEmptyBay, 0);
    station.park(0, parked);
    expect(station.firstEmptyBay, 1);
    station
      ..park(1, parked.copy())
      ..park(2, parked.copy());
    expect(station.isFull, isTrue);
    expect(station.firstEmptyBay, isNull);
    station.clear(1);
    expect(station.firstEmptyBay, 1);
    expect(() => station.park(0, parked), throwsStateError);
  });

  test('bays grow up to seven', () {
    final station = Station(bayCount: 6, columnCount: 6)..addBay();
    expect(station.bayCount, 7);
    expect(station.canAddBay, isFalse);
    expect(station.addBay, throwsStateError);
    expect(() => Station(bayCount: 8, columnCount: 6), throwsRangeError);
    expect(() => Station(bayCount: 0, columnCount: 6), throwsRangeError);
  });

  test('copy is independent', () {
    final station = Station(bayCount: 2, columnCount: 6)
      ..park(0, ParkedBus(bus: bus(1, 0, 0, 2, Heading.up, red), arrival: 0));
    final copy = station.copy();
    copy.bayAt(0)!.passengerCount = 3;
    copy.clear(0);
    expect(station.bayAt(0)!.passengerCount, 0);
    expect(copy.bayCount, 2);
  });
}
