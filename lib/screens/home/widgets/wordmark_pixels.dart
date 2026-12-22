/// The pixel-art logo of the home screen (roadmap 6.2): "BUS LOOP" in
/// chunky gold letters with a dark outline and a hard shadow, under a red
/// "PIXEL" plaque. Built once as rows of letters, one per pixel, painted
/// with [wordmarkColors]; `.` is transparent.
List<String> get wordmarkRows => _rows ??= _build();
List<String>? _rows;

/// Colors of the logo letters: `k` outline, `S` shadow, `l`/`y`/`d` gold
/// shine, face and shade, `r`/`R` plaque red and its shade, `w` white.
const wordmarkColors = <String, int>{
  'k': 0xFF1E2128,
  'S': 0x66000000,
  'l': 0xFFFFE478,
  'y': 0xFFF6C531,
  'd': 0xFFC4920F,
  'r': 0xFFE33C32,
  'R': 0xFFA02822,
  'w': 0xFFFFFFFF,
};

const _bigWord = 'BUS LOOP';
const _smallWord = 'PIXEL';

/// Letters 6 × 8 with strokes two pixels thick.
const _big = <String, List<String>>{
  'B': [
    '#####.',
    '##..##',
    '##..##',
    '#####.',
    '##..##',
    '##..##',
    '##..##',
    '#####.',
  ],
  'U': [
    '##..##',
    '##..##',
    '##..##',
    '##..##',
    '##..##',
    '##..##',
    '##..##',
    '.####.',
  ],
  'S': [
    '.####.',
    '##..##',
    '##....',
    '.####.',
    '....##',
    '....##',
    '##..##',
    '.####.',
  ],
  'L': [
    '##....',
    '##....',
    '##....',
    '##....',
    '##....',
    '##....',
    '##....',
    '######',
  ],
  'O': [
    '.####.',
    '##..##',
    '##..##',
    '##..##',
    '##..##',
    '##..##',
    '##..##',
    '.####.',
  ],
  'P': [
    '#####.',
    '##..##',
    '##..##',
    '##..##',
    '#####.',
    '##....',
    '##....',
    '##....',
  ],
};

/// Letters 3 × 5 for the plaque.
const _small = <String, List<String>>{
  'P': ['###', '#.#', '###', '#..', '#..'],
  'I': ['###', '.#.', '.#.', '.#.', '###'],
  'X': ['#.#', '#.#', '.#.', '#.#', '#.#'],
  'E': ['###', '#..', '##.', '#..', '###'],
  'L': ['#..', '#..', '#..', '#..', '###'],
};

/// Inked cells of [word] set in [font], one pixel between letters and
/// [space] pixels for a space.
List<List<bool>> _ink(String word, Map<String, List<String>> font, int space) {
  final height = font.values.first.length;
  final rows = List.generate(height, (_) => <bool>[]);
  for (var i = 0; i < word.length; i++) {
    final glyph = font[word[i]];
    for (var y = 0; y < height; y++) {
      if (i > 0) rows[y].add(false);
      if (glyph == null) {
        rows[y].addAll(List.filled(space, false));
      } else {
        rows[y].addAll(glyph[y].split('').map((c) => c == '#'));
      }
    }
  }
  return rows;
}

List<String> _build() {
  final big = _ink(_bigWord, _big, 2);
  final small = _ink(_smallWord, _small, 1);
  const plaqueHigh = 9; // the small letters, 2 pixels of red around
  final width = big.first.length + 2;
  // The plaque's bottom edge is the outline over the big letters.
  const top = plaqueHigh;
  final height = top + big.length + 3;
  final cells = List.generate(height, (_) => List.filled(width, '.'));
  bool inked(int x, int y) {
    final gy = y - top;
    final gx = x - 1;
    return gy >= 0 && gy < big.length && gx >= 0 && gx < big[gy].length
        ? big[gy][gx]
        : false;
  }

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      cells[y][x] = _bigCell(inked, x, y, y - top, big.length);
    }
  }
  _plaque(cells, small, width, plaqueHigh);
  return [for (final row in cells) row.join()];
}

/// One cell around the big word: face shaded by row, outline next to the
/// face, and a two-pixel shadow under the outline.
String _bigCell(
  bool Function(int x, int y) inked,
  int x,
  int y,
  int row,
  int rows,
) {
  if (inked(x, y)) {
    if (row < 2) return 'l';
    return row == rows - 1 ? 'd' : 'y';
  }
  bool outline(int cx, int cy) {
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (inked(cx + dx, cy + dy)) return true;
      }
    }
    return false;
  }

  if (outline(x, y)) return 'k';
  if (outline(x, y - 1) || outline(x, y - 2)) return 'S';
  return '.';
}

/// The red plaque with the small word, centered over the big one.
void _plaque(
  List<List<String>> cells,
  List<List<bool>> small,
  int width,
  int high,
) {
  final wide = small.first.length + 6;
  final left = (width - wide) ~/ 2;
  for (var y = 0; y < high; y++) {
    for (var x = 0; x < wide; x++) {
      final edge = y == 0 || y == high - 1 || x == 0 || x == wide - 1;
      final corner = (y == 0 || y == high - 1) && (x == 0 || x == wide - 1);
      if (corner) continue;
      cells[y][left + x] = edge ? 'k' : (y == high - 2 ? 'R' : 'r');
    }
  }
  for (var y = 0; y < small.length; y++) {
    for (var x = 0; x < small[y].length; x++) {
      if (small[y][x]) cells[y + 2][left + 3 + x] = 'w';
    }
  }
}
