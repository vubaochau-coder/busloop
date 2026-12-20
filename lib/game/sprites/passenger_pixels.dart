import '../../engine/model/bus_color.dart';

/// A passenger seen from the front, 16×16 pixels, in a shirt of their
/// color: the color alone tells which bus they wait for. Letters: `k`
/// outline, `h` hair, `s` skin, `c` shirt, `d` dark shirt; `.` is
/// transparent.
List<String> passengerPixels(BusColor color) => _body;

const _body = [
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
