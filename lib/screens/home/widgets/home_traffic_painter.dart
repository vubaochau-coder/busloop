import 'dart:ui';

import '../../../engine/model/bus_color.dart';
import '../../../game/sprites/sprite_sheet.dart';
import 'bus_side_pixels.dart';
import 'home_bus_drive.dart';
import 'home_bus_sprites.dart';
import 'home_headlight_painter.dart';

/// The buses driving by on the home screen's road (roadmap 5, 6.2), seen
/// from the side: westbound in the far half of the road, eastbound in the
/// near half, each bus near the middle of its half, a little higher or
/// lower on each pass. They drive at changing paces ([HomeBusDrive]),
/// their wheels turn with the road they cover and their bodies hop a pixel
/// over the joints of the road; at night their headlamps light the road
/// ahead. [unit] is one sprite pixel; the road's top edge is at
/// y = [roadTop].
final class HomeTrafficPainter {
  const HomeTrafficPainter({
    required this.unit,
    required this.roadTop,
    required this.night,
  });

  final double unit;
  final double roadTop;
  final bool night;

  static const _shadow = Color(0x59000000);

  /// Room off each side of the screen where buses come in and go out.
  static const double _offscreen = 60;

  /// How far each bus keeps off the middle of its half of the road, in
  /// pixels down: each pass across the screen a little higher or lower.
  static const _drifts = [0, 2, -1, 3, 1];

  /// Pixels between two joints of the road, where a bus hops.
  static const double _joint = 48;

  /// Each side of the road: buses (color, length in tiles), the leader
  /// first; driving east or west; the wheels' bottom, in pixels below
  /// [roadTop]; and how they drive.
  static final _sides = [
    _side(
      [(BusColor.blue, 2), (BusColor.purple, 3), (BusColor.orange, 2)],
      east: false,
      wheels: 26,
      speed: 9,
      shares: [5, 2, 3],
      paces: [(0.55, 1.3, 0), (0.7, 1.1, 2.1), (0.45, 1.5, 4.2)],
    ),
    _side(
      [(BusColor.yellow, 3), (BusColor.red, 2), (BusColor.green, 2)],
      east: true,
      wheels: 56,
      speed: 13,
      shares: [2, 4, 3],
      paces: [(0.6, 1.2, 1), (0.5, 1.4, 3.3), (0.75, 1.05, 5.1)],
    ),
  ];

  static (List<(BusColor, int)>, bool, double, HomeBusDrive) _side(
    List<(BusColor, int)> fleet, {
    required bool east,
    required double wheels,
    required double speed,
    required List<double> shares,
    required List<(double, double, double)> paces,
  }) => (
    fleet,
    east,
    wheels,
    HomeBusDrive(
      lengths: [for (final (_, length) in fleet) busSideLength(length)],
      speed: speed,
      shares: shares,
      paces: paces,
    ),
  );

  void paint(Canvas canvas, Size size, double time) {
    final span = size.width / unit + 2 * _offscreen;
    final buses = [
      for (final (fleet, east, wheels, drive) in _sides)
        for (final (i, run) in drive.runs(span, time).indexed)
          (
            fleet[i],
            east,
            run,
            Offset(
              _screenX(size, east, run % span),
              roadTop + (wheels + _drift(i, run, span) - busSideHeight) * unit,
            ),
          ),
    ];
    final lights = HomeHeadlightPainter(unit);
    if (night) {
      for (final ((_, length), east, run, at) in buses) {
        lights.paintBeam(
          canvas,
          _lamps(at, length, east, run).$1,
          east,
          top: at.dy,
          bottom: at.dy + (busSideHeight + 1) * unit,
        );
      }
    }
    for (final ((color, length), east, run, at) in buses) {
      _bus(canvas, at, color, length, east, run);
      if (night) {
        final (bulb, tail) = _lamps(at, length, east, run);
        lights.paintLamps(canvas, bulb, tail);
      }
    }
  }

  /// A bus with its top middle at [at], facing east or west, [run] pixels
  /// along the road, and its shadow on the road.
  void _bus(
    Canvas canvas,
    Offset at,
    BusColor color,
    int length,
    bool east,
    double run,
  ) {
    final long = busSideLength(length).toDouble();
    canvas.drawRect(
      Rect.fromLTWH(
        at.dx - (long / 2 - 2) * unit,
        at.dy + (busSideHeight - 2) * unit,
        (long - 4) * unit,
        2 * unit,
      ),
      Paint()..color = _shadow,
    );
    final wheel = HomeBusSprites.wheel((run / busSideTurnRun).floor());
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(east ? unit : -unit, unit)
      ..translate(-long / 2, 0);
    final body = HomeBusSprites.of(color, length, lit: night);
    _sprite(canvas, body, 0, -_hop(run));
    for (final x in busSideWheels(length)) {
      _sprite(canvas, wheel, x - busSideWheelSize ~/ 2, busSideWheelTop);
    }
    canvas.restore();
  }

  /// [image] drawn one pixel to one sprite pixel, its corner at x, y.
  void _sprite(Canvas canvas, Image image, num x, num y) {
    canvas.drawImage(
      image,
      Offset(x.toDouble(), y.toDouble()),
      SpriteSheet.paintFor(),
    );
  }

  /// How far down off the middle of its half of the road bus [i] keeps,
  /// [run] pixels along a road of [span]: the same for a whole pass, the
  /// next pass elsewhere.
  static int _drift(int i, double run, double span) =>
      _drifts[((run / span).floor() + 2 * i) % _drifts.length];

  /// How many pixels the body of a bus [run] pixels along the road is
  /// lifted off its wheels: one, just past each joint of the road.
  static int _hop(double run) => run % _joint < busSideTurnRun ? 1 : 0;

  /// The headlamp and the tail lamp of a bus with its top middle at [at],
  /// [run] pixels along the road.
  (Offset, Offset) _lamps(Offset at, int length, bool east, double run) {
    final dir = east ? 1.0 : -1.0;
    final half = busSideLength(length) / 2;
    final y = at.dy + (busSideLampRow + 1 - _hop(run)) * unit;
    return (
      Offset(at.dx + dir * (half - 1.5) * unit, y),
      Offset(at.dx - dir * (half - 1.5) * unit, y),
    );
  }

  /// Where a bus [run] pixels along its side of the road is across the
  /// screen.
  double _screenX(Size size, bool east, double run) =>
      east ? (run - _offscreen) * unit : size.width - (run - _offscreen) * unit;
}
