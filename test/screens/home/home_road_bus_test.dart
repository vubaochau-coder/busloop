import 'package:busloop/screens/home/widgets/bus_side_pixels.dart';
import 'package:busloop/screens/home/widgets/home_scene_painter.dart';
import 'package:busloop/screens/home/widgets/home_traffic_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const buses = HomeTrafficPainter.buses;

  test('buses are drawn from the farthest to the nearest', () {
    for (var i = 1; i < buses.length; i++) {
      expect(buses[i].wheels, greaterThan(buses[i - 1].wheels));
    }
  });

  for (final east in [false, true]) {
    group(east ? 'eastbound' : 'westbound', () {
      final side = [
        for (final bus in buses)
          if (bus.east == east) bus,
      ];

      test('buses keep different depths, so that they pass in front or '
          'behind each other', () {
        for (final a in side) {
          for (final b in side) {
            if (identical(a, b)) continue;
            expect((a.wheels - b.wheels).abs(), greaterThanOrEqualTo(5));
          }
        }
      });

      test('buses drive at different, steady speeds', () {
        final speeds = {for (final bus in side) bus.speed};
        expect(speeds, hasLength(side.length));
        for (final bus in side) {
          expect(bus.run(300, 10) - bus.run(300, 0), bus.speed * 10);
        }
      });

      test('buses keep in their half of the road', () {
        for (final bus in side) {
          final half = HomeScenePainter.roadHeight / 2;
          expect(bus.wheels, lessThanOrEqualTo(east ? 2 * half - 1 : half));
          expect(bus.wheels, greaterThan(east ? half : busSideHeight / 2));
        }
      });
    });
  }
}
