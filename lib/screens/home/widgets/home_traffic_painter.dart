import 'dart:ui';

import '../../../engine/model/bus_color.dart';
import '../../../game/sprites/sprite_sheet.dart';
import 'bus_side_pixels.dart';
import 'home_bus_sprites.dart';
import 'home_headlight_painter.dart';
import 'home_road_bus.dart';
import 'home_road_schedule.dart';

/// The buses driving by on the home screen's road (roadmap 5, 6.2), seen
/// from the side: westbound in the far half of the road, eastbound in the
/// near half, each on one of three tracks of its side at a steady speed,
/// as [HomeRoadSchedule] sends them; nearer tracks drawn over farther
/// ones, so overtaking buses pass in front or behind. Their wheels turn
/// with the road they cover and their bodies hop a pixel over the joints
/// of the road; at night their headlamps light the road ahead. [unit] is
/// one sprite pixel; the road's top edge is at y = [roadTop].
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

  /// Pixels between two joints of the road, where a bus hops.
  static const double _joint = 48;

  /// The schedules of the two sides, kept from frame to frame: by side
  /// and screen width.
  static final _schedules = <(bool, double), HomeRoadSchedule>{};

  void paint(Canvas canvas, Size size, double time) {
    final width = size.width / unit;
    final buses = [
      for (final east in [false, true])
        ...(_schedules[(east, width)] ??= HomeRoadSchedule(
          east,
          width,
        )).at(time),
    ]..sort((a, b) => a.wheels.compareTo(b.wheels));
    final placed = [
      for (final bus in buses)
        (
          bus,
          bus.run(time),
          Offset(
            _screenX(size, bus.east, bus.run(time) - HomeRoadSchedule.entry),
            roadTop + (bus.wheels - busSideHeight) * unit,
          ),
        ),
    ];
    final lights = HomeHeadlightPainter(unit);
    if (night) {
      for (final (HomeRoadBus(:length, :east), run, at) in placed) {
        lights.paintBeam(
          canvas,
          _lamps(at, length, east, run).$1,
          east,
          top: at.dy,
          bottom: at.dy + (busSideHeight + 1) * unit,
        );
      }
    }
    for (final (HomeRoadBus(:color, :length, :east), run, at) in placed) {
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

  /// Where a bus whose middle is [across] pixels from the edge where it
  /// comes in is on the screen.
  double _screenX(Size size, bool east, double across) =>
      east ? across * unit : size.width - across * unit;
}
