/// Width of a bus sprite in pixels: a 16-pixel tile less 1 pixel each side.
const busPixelWidth = 14;

/// Length of a bus sprite of [length] tiles, front at the top.
int busPixelLength(int length) => 16 * length - 2;

/// A bus of [length] tiles seen from above, front at the top (roadmap 6.2).
/// The front is round, with headlights, a wide windshield and mirrors
/// sticking out; the back is square and dark, with red tail lights.
/// Letters: `k` outline, `c` body, `d` dark body, `g` glass, `w` glass
/// shine, `y` headlight, `r` tail light; `.` is transparent.
List<String> busPixels(int length) {
  final middle = busPixelLength(length) - _front.length - _rear.length;
  return [..._front, for (var i = 0; i < middle; i++) _side, ..._rear];
}

/// Center of the seat count, in sprite pixels from the top-left corner:
/// the middle of the roof between the windshield and the rear panel.
(double, double) busLabelCenter(int length) => (
  busPixelWidth / 2,
  (_front.length + busPixelLength(length) - _rear.length) / 2,
);

const _front = [
  '...kkkkkkkk...',
  '..kyyccccyyk..',
  '.kcggggggggck.',
  '.kgwggggggggk.',
  'kkggggggggggkk',
  '.kcggggggggck.',
  '.kcccccccccck.',
];

const _side = '.kdccccccccdk.';

const _rear = [
  '.kddddddddddk.',
  '.kddddddddddk.',
  '.krrddddddrrk.',
  '..kkkkkkkkkk..',
];
