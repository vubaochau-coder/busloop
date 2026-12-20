/// Pixel glyphs for the seat count on buses (roadmap 6.2): 3 × 5 digits and
/// a 2 × 5 slash, so "4/4" is 10 pixels wide and fits between the bus sides, readable at one sprite pixel per screen pixel or two. `w` is
/// lit, `.` is transparent.
const digitPixels = [
  ['www', 'w.w', 'w.w', 'w.w', 'www'],
  ['.w.', 'ww.', '.w.', '.w.', 'www'],
  ['www', '..w', 'www', 'w..', 'www'],
  ['www', '..w', '.ww', '..w', 'www'],
  ['w.w', 'w.w', 'www', '..w', '..w'],
  ['www', 'w..', 'www', '..w', 'www'],
  ['www', 'w..', 'www', 'w.w', 'www'],
  ['www', '..w', '..w', '..w', '..w'],
  ['www', 'w.w', 'www', 'w.w', 'www'],
  ['www', 'w.w', 'www', '..w', 'www'],
];

const slashPixels = ['.w', '.w', '.w', 'w.', 'w.'];

/// "[seats]/[capacity]" in white, one pixel between glyphs, over a dark
/// shadow one pixel down and right (`k`), so it reads on any bus color.
List<String> seatLabelPixels(int seats, int capacity) {
  final glyphs = [
    for (final digit in '$seats'.split('')) digitPixels[int.parse(digit)],
    slashPixels,
    for (final digit in '$capacity'.split('')) digitPixels[int.parse(digit)],
  ];
  final text = [
    for (var y = 0; y < 5; y++)
      [for (final glyph in glyphs) glyph[y]].join('.'),
  ];
  return _shadowed(text);
}

List<String> _shadowed(List<String> text) {
  final width = text.first.length + 1;
  bool lit(int x, int y) =>
      y >= 0 && y < 5 && x >= 0 && x < width - 1 && text[y][x] == 'w';
  return [
    for (var y = 0; y < 6; y++)
      [
        for (var x = 0; x < width; x++)
          lit(x, y) ? 'w' : (lit(x - 1, y - 1) ? 'k' : '.'),
      ].join(),
  ];
}
