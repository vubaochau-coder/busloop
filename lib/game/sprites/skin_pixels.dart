import '../../economy/bus_skin.dart';
import 'bus_pixels.dart';

/// A bus of [length] tiles drawn with [skin], front at the top, in the
/// same frame as the city bus ([busPixelWidth] × [busPixelLength]) so the
/// seats count and every rule stay where they were (roadmap 10). The
/// city bus and the race car have the [arrow]; the rocket shows its front
/// by shape. Without its arrow the race car shows its driver instead.
///
/// Skins use the letters of `busPixels` plus `l` light body (the bus
/// color mixed with white), `X` gray and `S` light gray. Details never use
/// one of the six bus colors: only the bus's own color (`c`, `d`, `l`) and
/// neutral ones.
List<String> skinBusPixels(BusSkin skin, int length, {bool arrow = false}) =>
    switch (skin) {
      BusSkin.city => busPixels(length, arrow: arrow),
      BusSkin.rocket => _rocket(length),
      BusSkin.raceCar => _raceCar(length, arrow: arrow),
    };

/// The rocket, its body put together from plates: dark seams with rivets,
/// and a light on its round side broken by them.
List<String> _rocket(int length) {
  final rows = _build(length, _rocketFront, _rocketSide, _rocketRear);
  void put(int y, int x, String letters) =>
      rows[y] = rows[y].replaceRange(x, x + letters.length, letters);
  final end = rows.length - 8;
  for (var y = _rocketFront.length + 1; y < end; y++) {
    put(y, 5, 'l');
  }
  for (final seam in [11, if (length > 2) 20, end - 3]) {
    put(seam, 4, 'ddddddd');
    put(seam + 1, 4, 'lccdccd');
  }
  return rows;
}

List<String> _raceCar(int length, {required bool arrow}) {
  final rows = _build(length, _raceFront, _raceSide, _raceRear);
  _drawEngineCover(rows, length);
  if (arrow) {
    drawBusArrow(rows);
  } else {
    _drawDriver(rows, length);
  }
  return rows;
}

/// First row of the race car's cockpit: as far back as the seats count
/// allows.
int _cockpitTop(int length) => length == 2 ? 9 : 12;

void _put(List<String> rows, int y, int x, String letters) =>
    rows[y] = rows[y].replaceRange(x, x + letters.length, letters);

/// The engine cover of the race car, behind the arrow or the driver: it
/// narrows to the back, with a light ridge and vents in the dark body
/// color.
void _drawEngineCover(List<String> rows, int length) {
  const middle = busPixelWidth ~/ 2;
  final back = rows.length - 5;
  final cover = _cockpitTop(length) + 4;
  for (var y = cover + 4; y < back; y++) {
    _put(rows, y, middle, 'l');
  }
  for (final side in [-3, 3]) {
    for (var y = cover; y < back; y++) {
      final narrow = (y - cover) * 19 ~/ ((back - cover) * 10);
      _put(rows, y, middle + side - side.sign * narrow, 'd');
    }
  }
  for (var y = back - 7; y < back - 1; y += 2) {
    _put(rows, y, middle - 1, 'ddd');
  }
}

/// The race car out of the lot, where the arrow is gone: a light stripe on
/// its nose and the driver in a white helmet.
void _drawDriver(List<String> rows, int length) {
  const middle = busPixelWidth ~/ 2;
  final cockpit = _cockpitTop(length);
  for (var y = 1; y < cockpit; y++) {
    _put(rows, y, middle, 'l');
  }
  for (final side in [-3, 3]) {
    _put(rows, cockpit + 3, middle + side, 'k');
  }
  for (final (i, row) in _cockpit.indexed) {
    final x = row.indexOf(RegExp('[^.]'));
    _put(rows, cockpit + i, middle - 2 + x, row.replaceAll('.', ''));
  }
}

/// Windshield, then the driver's white helmet in a dark rim.
const _cockpit = [
  '.ggg.',
  'gwggg',
  'kgggk',
  'kaaak',
  'kaSak',
  'kSSSk',
  '.kkk.',
];

/// Whether buses of [skin] in the lot carry the white arrow on their roof.
bool skinHasArrow(BusSkin skin) => skin != BusSkin.rocket;

/// [front], then [side] as many times as needed, then [rear].
List<String> _build(
  int length,
  List<String> front,
  String side,
  List<String> rear,
) {
  final middle = busPixelLength(length) - front.length - rear.length;
  return [...front, for (var i = 0; i < middle; i++) side, ...rear];
}

/// Round nose with a dark tip and a porthole, small fins at the back
/// corners, nozzle with two lights. [_rocket] adds the plates.
const _rocketFront = [
  '......kkk......',
  '.....kdldk.....',
  '....kddlddk....',
  '...kcdddddck...',
  '...kcckkkcck...',
  '..kcckgagkcck..',
  '..kcckgggkcck..',
  '..kccckkkccck..',
];

const _rocketSide = '..kdcccccccdk..';

const _rocketRear = [
  '.kkdcccccccdkk.',
  'kddkccccccckddk',
  'kddkccccccckddk',
  'kdkkdddddddkkdk',
  'kk.kXXXXXXXk.kk',
  '...kXrrXrrXk...',
  '....kkkkkkk....',
];

/// Front wing in the dark body color, small front wheels against the
/// nose; big rear wheels and a gray rear wing with two
/// lights. Drawn by the project owner (2026-12-25), who then dropped the
/// dark cockpit: at the size of the lot it was only a black dot. On the
/// road [_drawDriver] adds one with a driver.
const _raceFront = [
  '..kkkkkkkkkkk..',
  '.kddddcccddddk.',
  '.kdk.dcccd.kdk.',
  '....kdcccdk....',
  '..kkkccccckkk..',
  '.kSXkccccckXSk.',
  '.kXXkccccckXXk.',
  '..kkkccccckkk..',
  '...kdcccccdk...',
];

const _raceSide = '..kdcccccccdk..';

const _raceRear = [
  '..kdcccccccdk..',
  '.kkdcccccccdkk.',
  'kSkdcccccccdkSk',
  'kXkdcccccccdkXk',
  'kXXkcdddddckXXk',
  '.kkkcdddddckkk.',
  '..kkkkdddkkkk..',
  '.kXXXXXXXXXXXk.',
  '.kXXrrXXXrrXXk.',
  '..kkkkkkkkkkk..',
];
