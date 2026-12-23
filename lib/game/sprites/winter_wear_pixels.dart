import 'dart:ui';

/// Winter clothes worn over a passenger when it snows (roadmap 6.2), on
/// the same 16×16 grid as `passenger_pixels.dart`: a ribbed knitted hat
/// with a pompom, a striped scarf with its end hanging at the side, and
/// coat buttons down the shirt. Letters: `k` outline, `w` knit, `r` rib,
/// `b` cuff or stripe, `p` pompom, `o` button; `.` is transparent. Pink
/// and brown, never white (lost on the pale passenger zone) nor a bus
/// color, so the shirt still tells which bus the passenger waits for.
const beaniePixels = [
  '.......kk.......',
  '......kppk......',
  '......kppk......',
  '.....kkwwkk.....',
  '....kwrwrwrk....',
  '....kwrwrwrk....',
  '...kbbbbbbbbk...',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
];

const scarfPixels = [
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '....kwbwbwbk....',
  '.....wb.........',
  '.....bw.........',
  '.....kk.........',
  '................',
  '................',
  '................',
];

const coatPixels = [
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '................',
  '........o.......',
  '................',
  '........o.......',
  '................',
  '................',
  '................',
];

/// The knits: a pink hat, a brown hat, the scarf, the coat buttons.
const winterKnits = [
  {
    'k': Color(0xFF1E2128),
    'w': Color(0xFFF29BC0),
    'r': Color(0xFFDA7AA4),
    'b': Color(0xFFC05C88),
    'p': Color(0xFFFFD6E6),
  },
  {
    'k': Color(0xFF1E2128),
    'w': Color(0xFF9A6A48),
    'r': Color(0xFF7F5436),
    'b': Color(0xFFD9B48A),
    'p': Color(0xFFD9B48A),
  },
  {'k': Color(0xFF1E2128), 'w': Color(0xFFF29BC0), 'b': Color(0xFF8A5A3C)},
  {'o': Color(0xFF1E2128)},
];
