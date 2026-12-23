import 'dart:ui';

import 'pixel_icon.dart';
import 'pixel_icon_settings_pixels.dart';
import 'pixel_palette.dart';

/// The 16×16 pixel map of each [PixelIcon], one string per row and one
/// letter per pixel; a letter missing from [pixelIconColors] (`.`) is
/// transparent. Every icon has a dark outline so it reads on the paper
/// sheets and on the dark screens alike.
extension PixelIconPixels on PixelIcon {
  List<String> get rows => switch (this) {
    PixelIcon.coin => _coin,
    PixelIcon.home => _home,
    PixelIcon.settings => _settings,
    PixelIcon.soundOn => soundOnPixels,
    PixelIcon.soundOff => soundOffPixels,
    PixelIcon.crane => _crane,
    PixelIcon.recolor => _recolor,
    PixelIcon.ad => _ad,
    PixelIcon.crown => _crown,
    PixelIcon.lock => _lock,
    PixelIcon.shop => _shop,
    PixelIcon.gift => _gift,
    PixelIcon.check => _check,
    PixelIcon.musicOn => musicOnPixels,
    PixelIcon.musicOff => musicOffPixels,
    PixelIcon.vibrate => vibratePixels,
    PixelIcon.language => languagePixels,
    PixelIcon.back => _back,
    PixelIcon.next => nextPixels,
    PixelIcon.scenery => sceneryPixels,
  };
}

/// Colors of the icon letters: `k` outline, `w` white, `y`/`Y`/`l` gold
/// and its shade and shine, `r`/`R` red, `b`/`B` blue, `g` green, `s`/`a`/`A`
/// light, mid and dark grey, `c` wall, `n`/`N` wood, `v` window glass. The
/// game colors match `bus_palette.dart`.
const pixelIconColors = <String, Color>{
  'k': PixelPalette.outline,
  'w': Color(0xFFFFFFFF),
  'y': Color(0xFFF6C531),
  'Y': Color(0xFFB88A12),
  'l': Color(0xFFFFF3B0),
  'r': Color(0xFFE33C32),
  'R': Color(0xFFA02822),
  'b': Color(0xFF548EE7),
  'B': Color(0xFF2758B0),
  'g': Color(0xFF3BAA50),
  's': Color(0xFFD7DBE0),
  'a': Color(0xFF9AA0A8),
  'A': Color(0xFF5C6370),
  'c': PixelPalette.paper,
  'n': Color(0xFF8A5A32),
  'N': Color(0xFF5A3A22),
  'v': Color(0xFFCFE8F5),
};

const _coin = [
  '................',
  '.....kkkkkk.....',
  '...kkyyyyyykk...',
  '..kyyllllyyyYk..',
  '..kylyyyyyyyYk..',
  '.kylyykkkkyyyYk.',
  '.kylykYYYYkyyYk.',
  '.kyyykYllYkyyYk.',
  '.kyyykYllYkyyYk.',
  '.kyyykYYYYkyyYk.',
  '.kyyyykkkkyyYYk.',
  '..kyyyyyyyyyYk..',
  '..kYyyyyyyyYYk..',
  '...kkYYYYYYkk...',
  '.....kkkkkk.....',
  '................',
];

const _home = [
  '................',
  '.......kk.......',
  '......krrk..kk..',
  '.....krrrrk.kNk.',
  '....krrrrrrkkNk.',
  '...krrrrrrrrkNk.',
  '..krrrrrrrrrrkk.',
  '.kRRRRRRRRRRRRk.',
  '.kkkcccccccckkk.',
  '...kcccccccck...',
  '...kcbbcknnck...',
  '...kcbbcknnck...',
  '...kccccknnck...',
  '...kccccknnck...',
  '...kkkkkkkkkk...',
  '................',
];

const _settings = [
  '......kkkk......',
  '..kk..kssk..kk..',
  '..kskksssskksk..',
  '...kssssssssk...',
  '..kssssssssaak..',
  '..ksssskksaaak..',
  'kkssssk..kaaaakk',
  'kssssk....kaaaak',
  'kssssk....kaaaak',
  'kkssssk..kaaaakk',
  '..kssaakkaaaak..',
  '..ksaaaaaaaaak..',
  '...kaaaaaaaak...',
  '..kakkaaaakkak..',
  '..kk..kaak..kk..',
  '......kkkk......',
];

const _crane = [
  '...kkk..........',
  'kkkkykkkkkkkkkk.',
  'kyyyyyyyyyyyyyk.',
  'kkkkYkkkkkkkkkk.',
  '..kYk......k....',
  '..kyk.....kak...',
  '..kYk.kkkkkkkkkk',
  '..kyk.krrrrrrrrk',
  '..kYk.kvvrvvrvvk',
  '..kyk.kvvrvvrvvk',
  '..kYk.krrrrrrrrk',
  '..kyk.kRRRRRRRRk',
  '..kYk.kkkkkkkkkk',
  '.kkkkk.kAk..kAk.',
  '.kAAAk..k....k..',
  '.kkkkk..........',
];

const _recolor = [
  '................',
  '.....kkkkkk.....',
  '...kkrrrrrrkk...',
  '..krkkkkkkkrrk..',
  '.krk.....kkrrkkk',
  '.kkk.....krrrrrk',
  '..........krrrk.',
  '...k.......krk..',
  '..kbk.......k...',
  '.kbbbk..........',
  'kbbbbbk.....kkk.',
  'kkkbbkk.....kbk.',
  '..kbbkkkkkkkbk..',
  '...kkbbbbbbkk...',
  '.....kkkkkk.....',
  '................',
];

const _ad = [
  '................',
  '....k.....k.....',
  '.....k...k......',
  '......k.k.......',
  '.kkkkkkkkkkkkkk.',
  '.kvvvvvvvvvvvvk.',
  '.kbbbkbbbbbbbBk.',
  '.kbbbkwkbbbbbBk.',
  '.kbbbkwwkbbbbBk.',
  '.kbbbkwwwkbbbBk.',
  '.kbbbkwwkbbbbBk.',
  '.kbbbkwkbbbbbBk.',
  '.kbbbkbbbbbbbBk.',
  '.kBBBBBBBBBBBBk.',
  '.kkkkkkkkkkkkkk.',
  '................',
];

const _crown = [
  '................',
  '................',
  '................',
  'kk.....kk.....kk',
  'klk...klyk...kyk',
  'klyk..klyk..kyyk',
  'klyyk.kyyk.kyyyk',
  'kyyyykyyyykyyyYk',
  'kyyyyyyyyyyyyyYk',
  'kyyryyyybyyyyrYk',
  'kyyyyyyyyyyyyyYk',
  'kYYYYYYYYYYYYYYk',
  'kkkkkkkkkkkkkkkk',
  '................',
  '................',
  '................',
];

const _lock = [
  '................',
  '.....kkkkkk.....',
  '....kssssssk....',
  '...kskkkkkksk...',
  '...ksk....kak...',
  '...ksk....kak...',
  '..kkkkkkkkkkkk..',
  '..klllllllllYk..',
  '..kyyyyyyyyyYk..',
  '..kyyyykkyyyYk..',
  '..kyyyykkyyyYk..',
  '..kyyyykkyyyYk..',
  '..kyyyyyyyyyYk..',
  '..kYYYYYYYYYYk..',
  '..kkkkkkkkkkkk..',
  '................',
];

const _shop = [
  '................',
  '................',
  '.kkkkkkkkkkkkkk.',
  'kwwrrwwrrwwrrwwk',
  'kwwrrwwrrwwrrwwk',
  'kRRkkRRkkRRkkRRk',
  '.kkcckkcckkcckk.',
  '.kcccccccccccck.',
  '.kckkkkcckkkkck.',
  '.kckvvkcckNnkck.',
  '.kckvvkcckNnkck.',
  '.kckkkkcckNnkck.',
  '.kccccccckNnkck.',
  '.kkkkkkkkkkkkkk.',
  '................',
  '................',
];

const _gift = [
  '................',
  '...kkk....kkk...',
  '..kyyyk..kyyyk..',
  '...kyykkkkyyk...',
  '....kkkyykkk....',
  '.kkkkkkkkkkkkkk.',
  '.krrrrryyrrrrrk.',
  '.kRRRRRYYRRRRRk.',
  '.kkkkkkkkkkkkkk.',
  '..krrrryyrrrrk..',
  '..krrrryyrrrrk..',
  '..krrrryyrrrrk..',
  '..krrrryyrrrrk..',
  '..kRRRRYYRRRRk..',
  '..kkkkkkkkkkkk..',
  '................',
];

const _check = [
  '................',
  '................',
  '................',
  '...........kkk..',
  '..........kggk..',
  '.........kggk...',
  '..kk....kggk....',
  '.kggk..kggk.....',
  '.kgggkkggk......',
  '..kgggggk.......',
  '...kgggk........',
  '....kgk.........',
  '.....k..........',
  '................',
  '................',
  '................',
];

const _back = [
  '................',
  '................',
  '.......kk.......',
  '......kwk.......',
  '.....kwwk.......',
  '....kwwwkkkkkkk.',
  '...kwwwwwwwwwwk.',
  '..kwwwwwwwwwwwk.',
  '..kwwwwwwwwwwwk.',
  '...kwwwwwwwwwwk.',
  '....kwwwkkkkkkk.',
  '.....kwwk.......',
  '......kwk.......',
  '.......kk.......',
  '................',
  '................',
];
