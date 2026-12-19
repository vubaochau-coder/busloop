import '../../engine/model/bus_color.dart';
import 'symbol_pixels.dart';

/// A passenger seen from the front, 16×16 pixels, with the symbol of its
/// color on the shirt. Letters: `k` outline, `h` hair, `s` skin, `c` shirt,
/// `d` dark shirt, `w` white; `.` is transparent.
List<String> passengerPixels(BusColor color) {
  final rows = [for (final row in _body) row.split('')];
  final symbol = symbolPixels[color]!;
  for (var y = 0; y < symbol.length; y++) {
    for (var x = 0; x < symbol[y].length; x++) {
      if (symbol[y][x] == 'w') rows[_symbolTop + y][_symbolLeft + x] = 'w';
    }
  }
  return [for (final row in rows) row.join()];
}

const _symbolTop = 9;
const _symbolLeft = 5;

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
