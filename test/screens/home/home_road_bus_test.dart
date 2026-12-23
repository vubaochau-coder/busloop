import 'package:busloop/screens/home/widgets/bus_side_pixels.dart';
import 'package:busloop/screens/home/widgets/home_road_schedule.dart';
import 'package:busloop/screens/home/widgets/home_scene_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // From the narrowest screen (96 pixels) to a wide one.
  final widths = [for (var width = 96.0; width <= 420; width += 18) width];

  for (final east in [false, true]) {
    group(east ? 'eastbound' : 'westbound', () {
      test('at every moment some bus shows, on any screen', () {
        for (final width in widths) {
          final schedule = HomeRoadSchedule(east, width);
          for (var time = 0.0; time < 600; time += 0.1) {
            expect(
              schedule.at(time).any((bus) => schedule.shows(bus, time)),
              isTrue,
              reason: 'width $width, time $time',
            );
          }
        }
      });

      test('buses on one track never touch, on any screen', () {
        for (final width in widths) {
          final schedule = HomeRoadSchedule(east, width);
          for (var time = 0.0; time < 600; time += 0.1) {
            final buses = schedule.at(time);
            for (final a in buses) {
              for (final b in buses) {
                if (identical(a, b) || a.wheels != b.wheels) continue;
                final apart = (a.run(time) - b.run(time)).abs();
                final room =
                    (busSideLength(a.length) + busSideLength(b.length)) / 2;
                expect(
                  apart,
                  greaterThanOrEqualTo(room + HomeRoadSchedule.minGap - 1e-6),
                  reason: 'width $width, time $time',
                );
              }
            }
          }
        }
      });

      test('buses take every track, speed, color and length', () {
        final schedule = HomeRoadSchedule(east, 130);
        final buses = {
          for (var time = 0.0; time < 600; time += 1) ...schedule.at(time),
        };
        expect({for (final bus in buses) bus.wheels}, hasLength(3));
        expect({for (final bus in buses) bus.speed}, hasLength(3));
        expect({for (final bus in buses) bus.color}, hasLength(6));
        expect({for (final bus in buses) bus.length}, {2, 3});
        for (final bus in buses) {
          expect(bus.east, east);
        }
      });

      test('the same moment always looks the same', () {
        final a = HomeRoadSchedule(east, 130).at(321);
        final b = HomeRoadSchedule(east, 130).at(321);
        expect(
          [for (final bus in a) (bus.color, bus.wheels, bus.born)],
          [for (final bus in b) (bus.color, bus.wheels, bus.born)],
        );
      });
    });
  }

  test('each side keeps to its half of the road', () {
    const half = HomeScenePainter.roadHeight / 2;
    for (final track in HomeRoadSchedule.westTracks) {
      expect(track, lessThan(half));
      expect(track, greaterThan(busSideHeight / 2));
    }
    for (final track in HomeRoadSchedule.eastTracks) {
      expect(track, greaterThan(half));
      expect(track, lessThan(HomeScenePainter.roadHeight));
    }
  });
}
