import 'dart:ui';

/// Winter clothes worn over a passenger when it snows (roadmap 6.2), on
/// the same 16×16 grid as `passenger_pixels.dart`: a knitted hat with a
/// pompom over the hair, and a striped scarf round the neck with its end
/// hanging. Letters: `k` outline, `w` knit, `b` the hat's band or the
/// scarf's stripe; `.` is transparent. Neutral colors, never a bus color,
/// so the shirt still tells which bus the passenger waits for.
const beaniePixels = [
  '................',
  '.......kk.......',
  '......kwwk......',
  '.....kkkkkk.....',
  '....kwwwwwwk....',
  '...kwwwwwwwwk...',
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
  '....kwbwbwwk....',
  '.......wk.......',
  '.......bk.......',
  '.......kk.......',
  '................',
  '................',
  '................',
];

/// The knits: a cream hat, a charcoal hat, then the scarf.
const winterKnits = [
  {'k': Color(0xFF1E2128), 'w': Color(0xFFEDE6D3), 'b': Color(0xFFC3B89E)},
  {'k': Color(0xFF1E2128), 'w': Color(0xFF5B616C), 'b': Color(0xFF3B4049)},
  {'k': Color(0xFF1E2128), 'w': Color(0xFFEDE6D3), 'b': Color(0xFF8A919C)},
];
