import '../../economy/bus_skin.dart';
import 'bus_pixels.dart';

/// A bus of [length] tiles drawn with [skin], front at the top, in the
/// same frame as the city bus ([busPixelWidth] × [busPixelLength]) so the
/// seats count and every rule stay where they were (roadmap 10). Only the
/// city bus has the [arrow]: the other skins show their front by shape.
///
/// Skins use the letters of `busPixels` plus `l` light body (the bus
/// color mixed with white), `X` gray and `S` light gray. Details never use
/// one of the six bus colors: only the bus's own color (`c`, `d`, `l`) and
/// neutral ones.
List<String> skinBusPixels(BusSkin skin, int length, {bool arrow = false}) =>
    switch (skin) {
      BusSkin.city => busPixels(length, arrow: arrow),
      BusSkin.rocket => _build(length, _rocketFront, _rocketSide, _rocketRear),
      BusSkin.raceCar => _build(length, _raceFront, _raceSide, _raceRear),
    };

/// Whether buses of [skin] in the lot carry the white arrow on their roof.
bool skinHasArrow(BusSkin skin) => skin == BusSkin.city;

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

/// Round nose with a porthole, small fins at the back corners, nozzle with
/// two lights.
const _rocketFront = [
  '......kkk......',
  '.....kccck.....',
  '....kccccck....',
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
/// nose, dark cockpit; big rear wheels and a gray rear wing with two
/// lights. Drawn by the project owner (2026-12-25).
const _raceFront = [
  '..kkkkkkkkkkk..',
  '.kddddcccddddk.',
  '.kdk.dcccd.kdk.',
  '....kdcccdk....',
  '..kkkccccckkk..',
  '.kSXkccgcckXSk.',
  '.kXXkcgggckXXk.',
  '..kkkcgggckkk..',
  '...kdckkkcdk...',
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
