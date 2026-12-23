import 'dart:ui';

/// A snowman, 14 × 16 pixels (roadmap 6.2): top hat, coal eyes and
/// buttons, a carrot nose and a red scarf. Letters: `k` outline, `w`
/// snow, `s` snow in shadow, `h` hat, `o` coal, `n` carrot, `r` scarf;
/// `.` is transparent. The scarf is far from any passenger, so its red
/// tells nothing about a bus.
const snowmanPixels = [
  '.....kkkk.....',
  '.....khhk.....',
  '....kkkkkk....',
  '....kwwwwk....',
  '...kwowwowk...',
  '...kwwnnwsk...',
  '....kwwwsk....',
  '...krrrrrrk...',
  '..kwwwwwrwsk..',
  '.kwwwwowwwwsk.',
  '.kwwwwwwwwwsk.',
  '.kwwwwowwwwsk.',
  '.kwwwwwwwwssk.',
  '..kwwwwwwwsk..',
  '...kkkkkkkk...',
  '..............',
];

const snowmanColors = {
  'k': Color(0xFF39404C),
  'w': Color(0xFFF6F9FC),
  's': Color(0xFFCAD5E3),
  'h': Color(0xFF2A2F36),
  'o': Color(0xFF1E2128),
  'n': Color(0xFFF08A3C),
  'r': Color(0xFFC8463C),
};
