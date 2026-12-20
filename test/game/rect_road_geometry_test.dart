import 'package:busloop/engine/legacy/layout/rect_layout_builder.dart';
import 'package:busloop/game/rect_road_geometry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final layout = const RectLayoutBuilder(
    columnCount: 10,
    visibleRows: 10,
  ).build();
  final geometry = RectRoadGeometry(layout);

  void expectNear(Offset actual, Offset expected) {
    expect((actual - expected).distance, lessThan(1e-3));
  }

  test('the loop starts at the left end of the bottom edge, heading right', () {
    final pose = geometry.onLoop(0);
    expectNear(pose.position, const Offset(2, 13));
    expect(pose.angle, closeTo(0, 1e-9));
  });

  test('curbs are drawn under their column centers', () {
    expectNear(
      geometry.onLoop(layout.curbPositions[3]).position,
      const Offset(5.5, 13),
    );
  });

  test('the loop is continuous and closes on itself', () {
    final points = geometry.loopOutline(2000);
    for (var i = 1; i < points.length; i++) {
      expect((points[i] - points[i - 1]).distance, lessThan(0.05));
    }
    expectNear(points.last, points.first);
  });

  test('the entry road ends where the loop begins, heading the same way', () {
    final end = geometry.onEntry(layout.entryLength);
    expectNear(end.position, geometry.onLoop(layout.entryS).position);
    expect(end.angle % (2 * 3.141592653589793), closeTo(0, 1e-4));
  });

  test('the exit road starts at the exit and heads right', () {
    final exit = geometry.onExit(0);
    expectNear(exit.position, geometry.onLoop(layout.exitS).position);
    expect(exit.angle, closeTo(0, 1e-9));
  });
}
