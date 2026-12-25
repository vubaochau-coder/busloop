import '../../economy/passenger_skin.dart';

/// A passenger seen from the front, 16×16 pixels, in the outfit of
/// [skin]; the shirt or suit is always of their color, so the color alone
/// tells which bus they wait for (roadmap 10). Letters: `k` outline, `h`
/// hair, `s` skin, `c` color, `d` color in shadow, `a` white, `g` dark
/// visor, `w` visor shine, `S` light gray, `X` gray; `.` is transparent.
List<String> passengerPixels(PassengerSkin skin) => switch (skin) {
  PassengerSkin.classic => _classic,
  PassengerSkin.astronaut => _astronaut,
  PassengerSkin.racer => _racer,
};

const _classic = [
  '................',
  '................',
  '................',
  '................',
  '.....kkkkkk.....',
  '....khhhhhhk....',
  '....kssssssk....',
  '....kskssksk....',
  '....kssssssk....',
  '....kcccccck....',
  '...kcccccccck...',
  '...kcccccccck...',
  '...kcccccccck...',
  '....kcccccck....',
  '....kdkkkkdk....',
  '....kkk..kkk....',
];

/// A white space helmet with a dark visor over a suit of their color,
/// with white gloves and a white zip: the suit covers half the sprite, so
/// a column of astronauts still reads by color.
const _astronaut = [
  '................',
  '................',
  '................',
  '.....kkkkkk.....',
  '....kaaaaaak....',
  '...kaggggggak...',
  '...kagwwgggak...',
  '...kSaaaaaaSk...',
  '...kcccaaccck...',
  '..kcccccccccck..',
  '..kcccccccccck..',
  '..kakcccccckak..',
  '...kcccccccck...',
  '...kcccccccck...',
  '....kdkkkkdk....',
  '....kkk..kkk....',
];

/// A racing helmet of their color with a white stripe and a wide dark
/// visor, over a racing suit with a white zip and gray gloves.
const _racer = [
  '................',
  '................',
  '................',
  '.....kkkkkk.....',
  '....kccaacck....',
  '...kcccaaccck...',
  '...kggggggggk...',
  '...kgwwgggggk...',
  '...kddddddddk...',
  '....kkkkkkkk....',
  '...kccaaaacck...',
  '..kccccaacccck..',
  '..kXkccaacckXk..',
  '...kcccccccck...',
  '....kdkkkkdk....',
  '....kkk..kkk....',
];
