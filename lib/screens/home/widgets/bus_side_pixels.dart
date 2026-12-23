/// A bus seen from the side and a little from above, front to the right,
/// for the home screen's road (roadmap 5, 6.2): the passengers and the
/// terminal there are drawn from the front, so the buses driving by are
/// seen from the side, not from above as in the lot. To look solid it
/// shows its roof (with an air conditioner), its side shaded from a light
/// top edge to a dark skirt, and its front face in shade with a sloped
/// windshield; windows with an inner shadow, a door behind the front
/// wheel, dark wheel wells, passengers in some windows. The wheels are
/// drawn apart ([busSideWheelPixels]) so that they can turn.
///
/// Letters: `k` outline, `t` roof, `l` light edge and stripe, `c` body,
/// `d` dark body, `D` darkest body and wheel wells, `g` glass, `G` glass
/// shadow, `w` glass shine, `y` headlight, `r` tail light, `m` roof unit
/// and bumper, `h` hair, `s` skin; `.` is transparent.
List<String> busSidePixels(int length) {
  final long = busSideLength(length);
  final rows = List.generate(busSideHeight, (_) => List.filled(long, '.'));
  _roof(rows, long);
  _side(rows, long);
  _windows(rows, long);
  _door(rows, long);
  _front(rows, long);
  for (final x in busSideWheels(length)) {
    _well(rows, x);
  }
  return [for (final row in rows) row.join()];
}

/// Height of the sprite in pixels, wheels included (they reach the bottom
/// row).
const busSideHeight = 24;

/// Row of the headlight and the tail light, from the top.
const busSideLampRow = 14;

/// Length of the sprite of a bus [length] tiles long.
int busSideLength(int length) => 16 * length + 8;

/// Row of the top of each wheel, from the top of the bus.
const busSideWheelTop = 15;

/// Size of a wheel, in pixels.
const busSideWheelSize = 9;

/// Pixels a bus drives while its wheels turn from one picture to the
/// next: an eighth of a wheel's round, the spokes turning by 45°.
const busSideTurnRun = 3.5;

/// Middles of the rear and front wheels, in pixels from the back.
List<int> busSideWheels(int length) => [9, busSideLength(length) - 11];

/// The face of the front, in pixels from the front end.
const _frontDepth = 4;

/// Roof seen from above: outlined, light, with a boxy unit on top; it
/// ends a little short of the front, over the sloped windshield.
void _roof(List<List<String>> rows, int long) {
  for (var y = 0; y <= 4; y++) {
    final end = long - _frontDepth - 3 + y; // slope over the windshield
    for (var x = 1; x <= end && x < long - 1; x++) {
      final edge = y == 0 || x == 1 || x == end;
      rows[y][x] = edge ? 'k' : (y == 4 ? 'l' : 't');
    }
  }
  for (var x = 6; x <= 15; x++) {
    rows[0][x] = 'k';
    rows[1][x] = x == 6 || x == 15 ? 'k' : 'm';
  }
}

/// The side: outlined, light along the top, a light stripe, darker down
/// to the skirt.
void _side(List<List<String>> rows, int long) {
  for (var y = 5; y <= 19; y++) {
    for (var x = 0; x < long - _frontDepth; x++) {
      final edge = x == 0 || y == 19;
      rows[y][x] = edge ? 'k' : _shade(y);
    }
  }
  rows[19][0] = '.';
  for (var y = 13; y <= 16; y++) {
    rows[y][1] = 'r';
  }
}

String _shade(int y) => switch (y) {
  5 => 'l',
  14 => 'l',
  16 || 17 => 'd',
  18 => 'D',
  _ => 'c',
};

/// Side windows from the back to the door, eight pixels apart, each with
/// a shadow under its top frame and a glint.
void _windows(List<List<String>> rows, int long) {
  final end = long - 24; // last pixel of the windows, before the door
  for (var x = 2; x <= end; x++) {
    rows[6][x] = 'k';
    rows[12][x] = 'k';
    final pillar = (x - 2) % 8 == 0 || x == end;
    for (var y = 7; y <= 11; y++) {
      rows[y][x] = pillar ? 'k' : (y == 7 ? 'G' : 'g');
    }
  }
  for (var x = 3; x < end; x += 8) {
    rows[8][x + 4] = 'w';
    rows[9][x + 3] = 'w';
    if ((x - 3) % 16 == 8) _rider(rows, x + 2);
  }
}

/// A passenger's head and shoulders in a window, [left] its first pixel,
/// in a shirt of the bus's color: they boarded the bus of their color.
void _rider(List<List<String>> rows, int left) {
  for (final (y, letter) in [(8, 'h'), (9, 's'), (10, 's')]) {
    rows[y][left] = letter;
    rows[y][left + 1] = letter;
  }
  for (var x = left - 1; x <= left + 2; x++) {
    rows[11][x] = 'c';
  }
}

/// A two-leaf glass door between the windows and the front wheel.
void _door(List<List<String>> rows, int long) {
  final left = long - 22;
  final right = long - 16;
  for (var x = left; x <= right; x++) {
    for (var y = 6; y <= 18; y++) {
      final edge = x == left || x == right || y == 6 || y == 18;
      final seam = x == (left + right) ~/ 2;
      rows[y][x] = edge || seam ? 'k' : (y == 7 ? 'G' : 'g');
    }
  }
}

/// The front face, in shade: a tall windshield sloping back under the
/// roof, a headlight, a bumper; a light edge where it meets the side.
void _front(List<List<String>> rows, int long) {
  final face = long - _frontDepth;
  for (var y = 2; y <= 19; y++) {
    for (var x = face; x < long; x++) {
      if (x > face - 4 + y) continue; // above the slope: sky
      final edge = x == long - 1 || y == 19 || x == face - 4 + y;
      rows[y][x] = edge ? 'k' : (y <= 12 ? 'g' : 'd');
    }
  }
  for (var y = 5; y <= 18; y++) {
    rows[y][face - 1] = y <= 12 ? 'k' : 'l';
  }
  for (var x = face; x < long - 1; x++) {
    rows[13][x] = 'k';
    rows[18][x] = 'm';
  }
  for (final x in [long - 3, long - 2]) {
    rows[busSideLampRow][x] = 'y';
    rows[busSideLampRow + 1][x] = 'y';
  }
  rows[6][long - 3] = 'w';
  rows[7][long - 3] = 'w';
}

/// A wheel seen from the side, [turn] 0 with its spokes upright (`+`),
/// 1 with them turned by 45° (`×`). Letters: `k` outline, `b` tire,
/// `m` hub; `.` is transparent.
List<String> busSideWheelPixels(int turn) => turn.isEven ? _upright : _turned;

const _upright = [
  '..kkkkk..',
  '.kbbbbbk.',
  'kbbmmmbbk',
  'kbmmbmmbk',
  'kbmbbbmbk',
  'kbmmbmmbk',
  'kbbmmmbbk',
  '.kbbbbbk.',
  '..kkkkk..',
];

const _turned = [
  '..kkkkk..',
  '.kbbbbbk.',
  'kbbmmmbbk',
  'kbmbmbmbk',
  'kbmmbmmbk',
  'kbmbmbmbk',
  'kbbmmmbbk',
  '.kbbbbbk.',
  '..kkkkk..',
];

/// The dark wheel well around the wheel whose middle is [middle] pixels
/// from the back.
void _well(List<List<String>> rows, int middle) {
  for (var y = 14; y <= 18; y++) {
    final reach = y == 14 ? 4 : 5;
    for (var x = middle - reach; x <= middle + reach; x++) {
      rows[y][x] = 'D';
    }
  }
}
