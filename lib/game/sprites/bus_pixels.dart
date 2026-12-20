/// Width of a bus sprite in pixels: a 16-pixel tile less 1 pixel each side.
const busPixelWidth = 14;

/// Length of a bus sprite of [length] tiles, front at the top.
int busPixelLength(int length) => 16 * length - 2;

/// A bus of [length] tiles seen from above, front at the top (roadmap 6.2):
/// headlights and windshield at the front, tail lights at the back, a
/// shaded edge along the roof. The symbol and the seats are drawn over it
/// at run time ([busSymbolCenter], [busSeatRect]). Letters: `k` outline,
/// `c` body, `d` dark body, `g` glass, `y` headlight, `r` tail light; `.`
/// is transparent.
List<String> busPixels(int length) {
  final bottom = busPixelLength(length) - 1;
  return [
    for (var y = 0; y <= bottom; y++)
      [for (var x = 0; x < busPixelWidth; x++) _pixel(x, y, bottom)].join(),
  ];
}

String _pixel(int x, int y, int bottom) {
  const right = busPixelWidth - 1;
  final edgeX = x == 0 || x == right;
  final edgeY = y == 0 || y == bottom;
  if (edgeX && edgeY) return '.';
  if (edgeX || edgeY) return 'k';
  final lamp = x == 2 || x == 3 || x == right - 3 || x == right - 2;
  if (y == 1 && lamp) return 'y';
  if (y == bottom - 1 && lamp) return 'r';
  if (y >= 2 && y <= 4 && x >= 2 && x <= right - 2) return 'g';
  if (x == 1 || x == right - 1 || y >= bottom - 2) return 'd';
  return 'c';
}

/// Center of the color symbol, in sprite pixels from the top-left corner:
/// right behind the windshield.
const busSymbolCenter = (7.0, 8.5);

/// Top-left corner of seat [seat] (4 × 5 pixels) on a bus of [length]:
/// two columns, one row per tile, centered on the roof behind the symbol.
(int, int) busSeatRect(int length, int seat) {
  const step = 7;
  final roofTop = 12;
  final roofBottom = busPixelLength(length) - 4;
  final rows = length;
  final top = roofTop + (roofBottom - roofTop - (rows * step - 2)) ~/ 2;
  return (seat.isEven ? 2 : 8, top + (seat ~/ 2) * step);
}
