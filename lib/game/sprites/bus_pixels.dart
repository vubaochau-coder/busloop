/// Width of a bus sprite in pixels: odd, so the 5-pixel arrow sits right in
/// the middle; half a pixel is left free on each side of its 16-pixel tile.
const busPixelWidth = 15;

/// Length of a bus sprite of [length] tiles, front at the top.
int busPixelLength(int length) => 16 * length - 2;

/// A bus of [length] tiles seen from above, front at the top (roadmap 6.2).
/// The front is round, with headlights, a wide dark windshield and mirrors
/// sticking out; the back is square and dark, with red tail lights. With
/// [arrow] (buses still in the lot), a white arrow on the roof just behind
/// the windshield points where the bus drives, with a dark shadow.
/// Letters: `k` outline, `c` body, `d` dark body, `g` glass, `w` glass
/// shine, `y` headlight, `r` tail light, `a` arrow; `.` is transparent.
List<String> busPixels(int length, {bool arrow = false}) {
  final middle = busPixelLength(length) - _front.length - _rear.length;
  final rows = [..._front, for (var i = 0; i < middle; i++) _side, ..._rear];
  if (arrow) drawBusArrow(rows);
  return rows;
}

/// First row of the arrow, one plain roof row behind the windshield.
const busArrowTop = 8;

/// Center of the seats-left count, in sprite pixels from the top-left
/// corner: the middle of the plain roof between the arrow (with its
/// shadow) and the rear panel. It stays there once the arrow is gone.
(double, double) busLabelCenter(int length) => (
  busPixelWidth / 2,
  (busArrowTop + _arrow.length + 1 + busPixelLength(length) - _rear.length) / 2,
);

/// Stamps the white arrow with its dark shadow on the roof of [rows], from
/// [busArrowTop] down.
void drawBusArrow(List<String> rows) {
  final left = (busPixelWidth - _arrow.first.length) ~/ 2;
  void stamp(int top, String letter) {
    for (var y = 0; y < _arrow.length; y++) {
      final row = rows[top + y].split('');
      for (var x = 0; x < _arrow[y].length; x++) {
        if (_arrow[y][x] == 'a') row[left + x] = letter;
      }
      rows[top + y] = row.join();
    }
  }

  stamp(busArrowTop + 1, 'd');
  stamp(busArrowTop, 'a');
}

/// Arrow B (roadmap 6.2): solid head, 3-pixel tail.
const _arrow = ['..a..', '.aaa.', 'aaaaa', '..a..', '..a..', '..a..'];

const _front = [
  '...kkkkkkkkk...',
  '..kyycccccyyk..',
  '.kcgggggggggck.',
  '.kgwgggggggggk.',
  'kkgggggggggggkk',
  '.kcgggggggggck.',
  '.kccccccccccck.',
];

const _side = '.kdcccccccccdk.';

const _rear = [
  '.kdddddddddddk.',
  '.kdddddddddddk.',
  '.krrdddddddrrk.',
  '..kkkkkkkkkkk..',
];
