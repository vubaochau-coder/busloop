import '../../engine/model/bus_color.dart';
import 'symbol_pixels.dart';

/// Width of a bus sprite in pixels (across the road).
const busPixelWidth = 20;

/// Length of a bus sprite in pixels, front at the top.
const busPixelLength = 36;

/// A bus seen from above, front at the top: windshield and headlights at the
/// front, side windows, the symbol of its color on the roof at twice the
/// size, a dark rear. The free seats are drawn over the rear half at run
/// time. Letters: `k` outline, `c` body, `d` dark body, `g` glass, `y`
/// headlight, `w` white; `.` is transparent.
List<String> busPixels(BusColor color) {
  final rows = [
    for (var y = 0; y < busPixelLength; y++)
      [for (var x = 0; x < busPixelWidth; x++) _base(x, y)],
  ];
  final symbol = symbolPixels[color]!;
  for (var y = 0; y < 10; y++) {
    for (var x = 0; x < 10; x++) {
      if (symbol[y ~/ 2][x ~/ 2] == 'w') rows[8 + y][5 + x] = 'w';
    }
  }
  return [for (final row in rows) row.join()];
}

String _base(int x, int y) {
  const right = busPixelWidth - 1;
  const bottom = busPixelLength - 1;
  final edgeX = x == 0 || x == right;
  final edgeY = y == 0 || y == bottom;
  final nearX = x <= 1 || x >= right - 1;
  final nearY = y <= 1 || y >= bottom - 1;
  if (nearX && nearY) return (x == 1 || x == right - 1) && !edgeY ? 'k' : '.';
  if (edgeX || edgeY) return 'k';
  if (y == 1 && (x == 3 || x == 4 || x == right - 4 || x == right - 3)) {
    return 'y';
  }
  if (y >= 2 && y <= 5 && x >= 3 && x <= right - 3) return 'g';
  if ((x == 1 || x == right - 1) && y >= 8 && y <= 29 && y % 4 < 2) {
    return 'g';
  }
  if (y >= bottom - 4) return 'd';
  return 'c';
}

/// Width of the squashed frame: two pixels wider.
const busSquashPixelWidth = busPixelWidth + 2;

/// Length of the squashed frame: two pixels shorter.
const busSquashPixelLength = busPixelLength - 2;

/// The frame drawn right after a passenger boards (roadmap 6.3: squash is a
/// frame, never a scaled image): [busPixels] with two plain body rows taken
/// out and the plain body column on each side doubled.
List<String> busSquashPixels(BusColor color) => [
  for (final (y, row) in busPixels(color).indexed)
    if (y != 7 && y != 26)
      row.substring(0, 3) + row.substring(2, 18) + row.substring(17),
];
