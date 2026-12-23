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

/// A Santa hat leaning right, its pompom up on the right: `r` red, `d`
/// red in shadow, `t` white trim, `p` pompom.
const santaHatPixels = [
  '................',
  '..........kkk...',
  '.........kpppk..',
  '......kkkkpppk..',
  '.....krrdkkkk...',
  '....krrrrrddk...',
  '...kttttttttk...',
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

/// The knits: a pink hat, a brown hat, the scarf, the coat buttons, the
/// Santa hat.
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
  {
    'k': Color(0xFF1E2128),
    'r': Color(0xFFC8303A),
    'd': Color(0xFF962430),
    't': Color(0xFFF4F1EA),
    'p': Color(0xFFF4F1EA),
  },
];
