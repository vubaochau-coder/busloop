import '../../engine/model/bus_color.dart';

/// The 5×5 symbol of each color, drawn on passenger shirts and bus roofs so
/// colors stay apart for color-blind players (roadmap 6.3). `w` is a white
/// pixel.
const Map<BusColor, List<String>> symbolPixels = {
  // Heart.
  BusColor.red: ['.w.w.', 'wwwww', 'wwwww', '.www.', '..w..'],
  // Diamond.
  BusColor.blue: ['..w..', '.www.', 'wwwww', '.www.', '..w..'],
  // Star.
  BusColor.yellow: ['..w..', '..w..', 'wwwww', '.w.w.', 'w...w'],
  // Cross.
  BusColor.green: ['..w..', '..w..', 'wwwww', '..w..', '..w..'],
  // Moon.
  BusColor.purple: ['.www.', 'ww...', 'w....', 'ww...', '.www.'],
  // Triangle.
  BusColor.orange: ['..w..', '.www.', '.www.', 'wwwww', '.....'],
};
