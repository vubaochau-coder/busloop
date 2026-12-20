import 'package:busloop/engine/legacy/layout/rect_layout_builder.dart';
import 'package:busloop/engine/legacy/math/fixed_point.dart';
import 'package:busloop/engine/legacy/simulation/sim_config.dart';
import 'package:test/test.dart';

void main() {
  final layout = const RectLayoutBuilder(
    columnCount: 10,
    visibleRows: 12,
  ).build();

  test('the loop is two straights per side plus four corners', () {
    expect(layout.perimeter, 2 * (10 + 12) * unitsPerTile + 4 * 6434);
  });

  test('curbs sit at tile centers along the bottom edge', () {
    expect(layout.curbPositions, hasLength(10));
    expect(layout.curbPositions.first, unitsPerTile ~/ 2);
    expect(layout.curbPositions.last, 9 * unitsPerTile + unitsPerTile ~/ 2);
    expect(layout.entryS, 0);
    expect(layout.exitS, 10 * unitsPerTile);
  });

  test('the smallest layout still fits one more bus than the loop allows', () {
    const config = SimConfig();
    final small = const RectLayoutBuilder(
      columnCount: 6,
      visibleRows: 10,
    ).build();
    expect(small.perimeter, greaterThan(6 * config.minGap));
  });

  test('distanceAhead wraps around the loop', () {
    expect(layout.distanceAhead(10, 30), 20);
    expect(layout.distanceAhead(30, 10), layout.perimeter - 20);
  });
}
