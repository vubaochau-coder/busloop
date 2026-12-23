import 'dart:ui';

/// Winter clothes worn over a passenger when it snows (roadmap 6.2), on
/// the same 16×16 grid as `passenger_pixels.dart`: a ribbed knitted hat
/// with a pompom, a striped scarf with its end hanging at the side, and
/// coat buttons down the shirt. Letters: `k` outline, `w` knit, `r` rib,
/// `b` cuff or stripe, `p` pompom, `o` button; `.` is transparent. Light,
/// neutral colors, never a bus color: they stand out on the dark road and
/// the shirt still tells which bus the passenger waits for.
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

/// The knits: a cream hat, a pale grey hat, the scarf, the coat buttons.
const winterKnits = [
  {
    'k': Color(0xFF1E2128),
    'w': Color(0xFFF6F1E4),
    'r': Color(0xFFDCD2BE),
    'b': Color(0xFFC8BBA0),
    'p': Color(0xFFFFFFFF),
  },
  {
    'k': Color(0xFF1E2128),
    'w': Color(0xFFDDE2E8),
    'r': Color(0xFFBEC5CF),
    'b': Color(0xFFA3ACB8),
    'p': Color(0xFFFFFFFF),
  },
  {'k': Color(0xFF1E2128), 'w': Color(0xFFF6F1E4), 'b': Color(0xFF9AA1AC)},
  {'o': Color(0xFF1E2128)},
];
