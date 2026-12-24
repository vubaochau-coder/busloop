/// Hand-drawn maps of the digits and the `x` of a count, 7 rows high and
/// 3–5 columns wide, `#` lit, `.` empty. Drawn as pixel art, not with the
/// pixel font, so small counts stay sharp: in the font a `2` at chip size
/// reads like an `8`.
const pixelDigitRows = <String, List<String>>{
  '0': ['.##.', '#..#', '#..#', '#..#', '#..#', '#..#', '.##.'],
  '1': ['.#.', '##.', '.#.', '.#.', '.#.', '.#.', '###'],
  '2': ['.##.', '#..#', '...#', '..#.', '.#..', '#...', '####'],
  '3': ['###.', '...#', '...#', '.##.', '...#', '...#', '###.'],
  '4': ['..#.', '.##.', '#.#.', '#.#.', '####', '..#.', '..#.'],
  '5': ['####', '#...', '###.', '...#', '...#', '#..#', '.##.'],
  '6': ['.##.', '#...', '#...', '###.', '#..#', '#..#', '.##.'],
  '7': ['####', '...#', '..#.', '..#.', '.#..', '.#..', '.#..'],
  '8': ['.##.', '#..#', '#..#', '.##.', '#..#', '#..#', '.##.'],
  '9': ['.##.', '#..#', '#..#', '.###', '...#', '...#', '.##.'],
  'x': ['.....', '.....', '#...#', '.#.#.', '..#..', '.#.#.', '#...#'],
};

/// Rows of every map in [pixelDigitRows].
const pixelDigitHeight = 7;

/// Letters drawn as mapped, without the bold stroke the digits get: a bold
/// `x` closes into a blot.
const pixelThinLetters = {'x'};
