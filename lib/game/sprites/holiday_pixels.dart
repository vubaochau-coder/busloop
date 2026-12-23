import 'dart:ui';

/// Christmas decorations (roadmap 6.2), pixel maps like the other
/// sprites; `.` is transparent.
///
/// The tree, 13 × 20: `k` outline, `g` needles, `G` lit needles, `t`
/// trunk, `y` star, `r` and `o` baubles (lights at night).
const christmasTreePixels = [
  '......y......',
  '.....yyy.....',
  '......y......',
  '.....kgk.....',
  '....kgGgk....',
  '...kgrggGk...',
  '....kgggk....',
  '...kGgggok...',
  '..kgggrgggk..',
  '...kgggggk...',
  '..kgoggGggk..',
  '.kgggGgggrgk.',
  '..kggggggok..',
  '.kgrgggGgggk.',
  'kgggggogggrgk',
  'kGgggggggggGk',
  '.kkkkkkkkkkk.',
  '.....ktk.....',
  '.....ktk.....',
  '....kkkkk....',
];

/// A wreath with a red bow, 9 × 9: `k` outline, `g` leaves, `G` lit
/// leaves, `r` bow, `b` berries.
const wreathPixels = [
  '..kkkkk..',
  '.kgGgbgk.',
  'kgbkkkGgk',
  'kGgk.kgbk',
  'kgGk.kGgk',
  'kbgkkkgGk',
  '.kgrrrgk.',
  '..krkrk..',
  '..kr.rk..',
];

/// A present, 7 × 7: `k` outline, `x` box, `y` ribbon and bow.
const giftPixels = [
  '..y.y..',
  '...y...',
  'kkkykkk',
  'kxxyxxk',
  'kyyyyyk',
  'kxxyxxk',
  'kkkkkkk',
];

/// Box and ribbon colors of the presents, in turn.
const giftColors = [
  {'k': Color(0xFF1E2128), 'x': Color(0xFFD9363E), 'y': Color(0xFFFFD84A)},
  {'k': Color(0xFF1E2128), 'x': Color(0xFF2F7D4A), 'y': Color(0xFFF4F1EA)},
  {'k': Color(0xFF1E2128), 'x': Color(0xFFFFD84A), 'y': Color(0xFFD9363E)},
];

/// The red of the stripes wound round the lamp posts, like candy canes.
const candyStripe = Color(0xFFD9363E);

const holidayColors = {
  'k': Color(0xFF1B3A28),
  'g': Color(0xFF2F7D4A),
  'G': Color(0xFF52A866),
  't': Color(0xFF7A4E2E),
  'y': Color(0xFFFFD84A),
  'r': Color(0xFFD9363E),
  'o': Color(0xFFFFB238),
  'b': Color(0xFFD9363E),
};

/// The garland's bulbs, in turn along the awning.
const garlandBulbs = [
  Color(0xFFFFD84A),
  Color(0xFFD9363E),
  Color(0xFFFFF4D6),
  Color(0xFF3FAE66),
];
