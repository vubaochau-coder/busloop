/// A bus seen from the side, front to the right, for the home screen's
/// road (roadmap 5, 6.2): the passengers and the terminal there are drawn
/// from the front, so the buses driving by are seen from the side, not
/// from above as in the lot. A row of windows, a door behind the front
/// wheel, a tall windshield, a light stripe along the body, a headlight
/// and a tail light, two wheels, passengers in some windows.
///
/// Letters: `k` outline, `c` body, `d` dark body, `l` light stripe and
/// roof shine, `g` glass, `w` glass shine, `y` headlight, `r` tail light,
/// `b` tire, `m` hub, `h` hair, `s` skin; `.` is transparent.
List<String> busSidePixels(int length) {
  final long = busSideLength(length);
  final rows = List.generate(busSideHeight, (_) => List.filled(long, '.'));
  _body(rows, long);
  _windows(rows, long);
  _door(rows, long);
  for (final x in busSideWheels(length)) {
    _wheel(rows, x);
  }
  return [for (final row in rows) row.join()];
}

/// Height of the sprite in pixels, wheels included.
const busSideHeight = 20;

/// Row of the headlight and the tail light, from the top.
const busSideLampRow = 11;

/// Length of the sprite of a bus [length] tiles long.
int busSideLength(int length) => 16 * length + 8;

/// Middles of the rear and front wheels, in pixels from the back.
List<int> busSideWheels(int length) => [8, busSideLength(length) - 9];

void _body(List<List<String>> rows, int long) {
  for (var y = 1; y <= 15; y++) {
    for (var x = 0; x < long; x++) {
      final edge = y == 1 || y == 15 || x == 0 || x == long - 1;
      rows[y][x] = edge ? 'k' : _paint(y);
    }
  }
  // Rounded corners, rounder at the front.
  for (final (x, y) in [(0, 1), (long - 1, 1), (long - 2, 1), (0, 15)]) {
    rows[y][x] = '.';
  }
  rows[2][long - 2] = 'k';
  rows[busSideLampRow][long - 2] = 'y';
  rows[busSideLampRow + 1][long - 2] = 'y';
  for (var y = 10; y <= 12; y++) {
    rows[y][1] = 'r';
  }
}

/// Body color by row: roof shine, body, light stripe, dark skirt.
String _paint(int y) => switch (y) {
  2 => 'l',
  11 => 'l',
  14 => 'd',
  _ => 'c',
};

/// Side windows from the back to the door, eight pixels apart, and the
/// tall windshield at the front.
void _windows(List<List<String>> rows, int long) {
  final end = long - 21; // last pixel of the windows, before the door
  for (var x = 2; x <= end; x++) {
    rows[3][x] = 'k';
    rows[9][x] = 'k';
    final pillar = (x - 2) % 8 == 0 || x == end;
    for (var y = 4; y <= 8; y++) {
      rows[y][x] = pillar ? 'k' : 'g';
    }
  }
  for (var x = 3; x < end; x += 8) {
    rows[4][x] = 'w';
    rows[4][x + 1] = 'w';
    rows[5][x] = 'w';
    if ((x - 3) % 16 == 8) _rider(rows, x + 3);
  }
  for (var x = long - 7; x <= long - 2; x++) {
    for (var y = 3; y <= 10; y++) {
      final edge = x == long - 7 || y == 3 || y == 10;
      rows[y][x] = edge ? 'k' : 'g';
    }
  }
  rows[4][long - 6] = 'w';
  rows[5][long - 6] = 'w';
  rows[4][long - 5] = 'w';
}

/// A passenger's head and shoulders in a window, [left] its first pixel,
/// in a shirt of the bus's color: they boarded the bus of their color.
void _rider(List<List<String>> rows, int left) {
  rows[5][left] = 'h';
  rows[5][left + 1] = 'h';
  rows[6][left] = 's';
  rows[6][left + 1] = 's';
  rows[7][left] = 's';
  rows[7][left + 1] = 's';
  for (var x = left - 1; x <= left + 2; x++) {
    rows[8][x] = 'c';
  }
}

/// A two-leaf glass door between the windows and the front wheel.
void _door(List<List<String>> rows, int long) {
  final left = long - 18;
  final right = long - 12;
  for (var x = left; x <= right; x++) {
    for (var y = 3; y <= 14; y++) {
      final edge = x == left || x == right || y == 3 || y == 14;
      final seam = x == (left + right) ~/ 2;
      rows[y][x] = edge || seam ? 'k' : 'g';
    }
  }
}

const _wheel7 = [
  '..kkk..',
  '.kbbbk.',
  'kbmmmbk',
  'kbmbmbk',
  'kbmmmbk',
  '.kbbbk.',
  '..kkk..',
];

void _wheel(List<List<String>> rows, int middle) {
  for (var y = 0; y < _wheel7.length; y++) {
    for (var x = 0; x < _wheel7[y].length; x++) {
      final letter = _wheel7[y][x];
      if (letter == '.') continue;
      rows[13 + y][middle - 3 + x] = letter;
    }
  }
}
