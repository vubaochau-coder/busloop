/// The pixel-art logo of the home screen (roadmap 6.2): "RUMBUS" in
/// chunky gold letters with a dark outline and a hard shadow. Built once as
/// rows of letters, one per pixel, painted with [wordmarkColors]; `.` is
/// transparent.
List<String> get wordmarkRows => _rows ??= _build();
List<String>? _rows;

/// Colors of the logo letters: `k` outline, `S` shadow, `l`/`y`/`d` gold
/// shine, face and shade.
const wordmarkColors = <String, int>{
  'k': 0xFF1E2128,
  'S': 0x66000000,
  'l': 0xFFFFE478,
  'y': 0xFFF6C531,
  'd': 0xFFC4920F,
};

const _word = 'RUMBUS';

/// Letters 8 rows high with strokes two pixels thick (6 wide, M 8 wide).
const _big = <String, List<String>>{
  'R': [
    '#####.',
    '##..##',
    '##..##',
    '#####.',
    '####..',
    '##.##.',
    '##..##',
    '##..##',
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
  'M': [
    '##....##',
    '###..###',
    '########',
    '##.##.##',
    '##....##',
    '##....##',
    '##....##',
    '##....##',
  ],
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
};

/// Inked cells of [word], one pixel between letters.
List<List<bool>> _ink(String word) {
  final height = _big.values.first.length;
  final rows = List.generate(height, (_) => <bool>[]);
  for (var i = 0; i < word.length; i++) {
    final glyph = _big[word[i]]!;
    for (var y = 0; y < height; y++) {
      if (i > 0) rows[y].add(false);
      rows[y].addAll(glyph[y].split('').map((c) => c == '#'));
    }
  }
  return rows;
}

List<String> _build() {
  final big = _ink(_word);
  final width = big.first.length + 2;
  // One row of outline above the letters, outline and shadow below.
  const top = 1;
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
