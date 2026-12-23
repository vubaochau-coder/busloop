import 'package:busloop/screens/home/widgets/home_bus_drive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const drive = HomeBusDrive(
    lengths: [40, 56, 40],
    speed: 9,
    shares: [5, 2, 3],
    paces: [(0.55, 1.3, 0), (0.7, 1.1, 2.1), (0.45, 1.5, 4.2)],
  );

  // From the narrowest screen (96 pixels and the room off both sides) to
  // a wide one.
  final spans = [for (var span = 216.0; span <= 420; span += 17) span];

  test('buses never come closer than the smallest gap', () {
    for (final span in spans) {
      for (var time = 0.0; time < 300; time += 0.1) {
        final runs = drive.runs(span, time);
        for (var i = 0; i < runs.length; i++) {
          final next = (i + 1) % runs.length;
          final behind = i + 1 < runs.length ? runs[next] : runs[0] - span;
          final gap =
              runs[i] - behind - drive.lengths[i] / 2 - drive.lengths[next] / 2;
          expect(
            gap,
            greaterThanOrEqualTo(HomeBusDrive.minGap - 1e-9),
            reason: 'span $span, time $time, behind bus $i',
          );
        }
      }
    }
  });

  test('buses never stop or back up', () {
    for (final span in spans) {
      var last = drive.runs(span, 0);
      for (var time = 0.1; time < 300; time += 0.1) {
        final runs = drive.runs(span, time);
        for (var i = 0; i < runs.length; i++) {
          expect(runs[i], greaterThan(last[i]));
        }
        last = runs;
      }
    }
  });

  test('each bus drives now faster, now slower than the others', () {
    final speeds = <double>[];
    for (var time = 0.0; time < 60; time += 0.5) {
      final now = drive.runs(300, time);
      final soon = drive.runs(300, time + 0.1);
      speeds.add((soon[0] - now[0]) / 0.1 - (soon[1] - now[1]) / 0.1);
    }
    expect(speeds.reduce((a, b) => a < b ? a : b), lessThan(-3));
    expect(speeds.reduce((a, b) => a > b ? a : b), greaterThan(3));
  });
}
