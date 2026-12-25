/// Pixel maps of the settings icons, split from `pixel_icon_pixels.dart`
/// (see `pixelIconColors`): white shapes on colored tiles, all the same
/// size, so the rows of the sheet read as one set (roadmap 6.3).
library;

/// A 16 × 16 tile with a dark outline and cut corners holding [shape] (10
/// wide, up to 10 high) in its middle. The tile is filled with [fill],
/// [light] along its top and [dark] along its bottom and under [shape].
List<String> _tile(
  List<String> shape, {
  required String fill,
  required String light,
  required String dark,
}) {
  final top = 2 + (12 - shape.length) ~/ 2;
  bool drawn(int x, int y) {
    final row = y - top, column = x - 3;
    if (row < 0 || row >= shape.length) return false;
    return column >= 0 && column < 10 && shape[row][column] != '.';
  }

  String at(int x, int y) {
    final fromSide = x < 8 ? x : 15 - x;
    final fromEnd = y < 8 ? y : 15 - y;
    if (fromSide + fromEnd < 2) return '.';
    if (fromSide == 0 || fromEnd == 0) return 'k';
    if (fromSide == 1 && fromEnd == 1) return 'k';
    if (drawn(x, y)) return shape[y - top][x - 3];
    if (y == 14 || drawn(x, y - 1)) return dark;
    return y == 1 ? light : fill;
  }

  return [
    for (var y = 0; y < 16; y++) [for (var x = 0; x < 16; x++) at(x, y)].join(),
  ];
}

/// Two joined notes on purple: the music is on.
final musicOnPixels = _tile(
  const [
    '..wwwwwwww',
    '..wwwwwwww',
    '..ww....ww',
    '..ww....ww',
    '..ww....ww',
    '.www...www',
    'wwww..wwww',
    'wwww..wwww',
    '.ww....ww.',
  ],
  fill: 'm',
  light: 'h',
  dark: 'M',
);

/// A note and a cross on gray: the music is off.
final musicOffPixels = _tile(
  const [
    '...wwwwww.',
    '...wwwwww.',
    '...ww.....',
    '...ww.....',
    '...ww.....',
    '.wwww.w..w',
    'wwwww..ww.',
    'wwwww..ww.',
    '.www..w..w',
  ],
  fill: 'd',
  light: 'x',
  dark: 'D',
);

/// A speaker with waves on red: the sound effects are on.
final soundOnPixels = _tile(
  const [
    '....w.....',
    '...ww...w.',
    '..www....w',
    'wwwww.w..w',
    'wwwww..w.w',
    'wwwww..w.w',
    'wwwww.w..w',
    '..www....w',
    '...ww...w.',
    '....w.....',
  ],
  fill: 't',
  light: 'i',
  dark: 'T',
);

/// A speaker and a cross on gray: the sound effects are off.
final soundOffPixels = _tile(
  const [
    '....w.....',
    '...ww.....',
    '..www.....',
    'wwwww.w..w',
    'wwwww..ww.',
    'wwwww..ww.',
    'wwwww.w..w',
    '..www.....',
    '...ww.....',
    '....w.....',
  ],
  fill: 'd',
  light: 'x',
  dark: 'D',
);

/// A globe on blue: the language.
final languagePixels = _tile(
  const [
    '..wwwwww..',
    '.w..ww..w.',
    'w..w..w..w',
    'wwwwwwwwww',
    'w..w..w..w',
    'w..w..w..w',
    'wwwwwwwwww',
    'w..w..w..w',
    '.w..ww..w.',
    '..wwwwww..',
  ],
  fill: 'u',
  light: 'q',
  dark: 'U',
);

/// A sun behind a cloud on teal: the time of day and the weather.
final sceneryPixels = _tile(
  const [
    '.....yyy..',
    '....yyyyy.',
    '....yyyyy.',
    '..wwwyyyy.',
    '.wwwwwyy..',
    'wwwwwwwww.',
    'wwwwwwwwww',
    'wwwwwwwwww',
    '.wwwwwwww.',
  ],
  fill: 'e',
  light: 'j',
  dark: 'E',
);

/// A bus from the front, its headlights on, on green: the driving effects.
final busEffectsPixels = _tile(
  const [
    '.wwwwwwww.',
    'wwwwwwwwww',
    'w........w',
    'w........w',
    'w........w',
    'wwwwwwwwww',
    'wyywwwwyyw',
    'wyywwwwyyw',
    'wwwwwwwwww',
    '.ww....ww.',
  ],
  fill: 'f',
  light: 'z',
  dark: 'F',
);

/// A small gray arrow pointing right.
const nextPixels = [
  '................',
  '................',
  '................',
  '................',
  '......kk........',
  '......kak.......',
  '.......kak......',
  '........kak.....',
  '........kak.....',
  '.......kak......',
  '......kak.......',
  '......kk........',
  '................',
  '................',
  '................',
  '................',
];

/// An empty check box.
const boxEmptyPixels = [
  '................',
  '..kkkkkkkkkkkk..',
  '.kssssssssssssk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '.kwwwwwwwwwwwwk.',
  '..kkkkkkkkkkkk..',
  '................',
];

/// A green check box with a white tick.
const boxCheckedPixels = [
  '................',
  '..kkkkkkkkkkkk..',
  '.kggggggggggggk.',
  '.kggggggggggggk.',
  '.kgggggggggwwgk.',
  '.kggggggggwwwgk.',
  '.kgggggggwwwggk.',
  '.kgwwgggwwwgggk.',
  '.kgwwwgwwwggggk.',
  '.kggwwwwwgggggk.',
  '.kgggwwwggggggk.',
  '.kggggwgggggggk.',
  '.kggggggggggggk.',
  '.kGGGGGGGGGGGGk.',
  '..kkkkkkkkkkkk..',
  '................',
];

/// A white arrow going round: the level again from its start.
const restartPixels = [
  '................',
  '.....kkkkkk..k..',
  '....kwwwwwwkkwk.',
  '...kwwwwwwwwwwk.',
  '..kwwwkkkkwwwwk.',
  '.kwwwk...kwwwwk.',
  '.kwwk...kwwwwwk.',
  '.kwwk..kwwwwwwk.',
  '.kwwk...kkkkkk..',
  '.kwwk......kwwk.',
  '.kwwwk....kwwwk.',
  '..kwwwkkkkwwwk..',
  '...kwwwwwwwwk...',
  '....kwwwwwwk....',
  '.....kkkkkk.....',
  '................',
];
