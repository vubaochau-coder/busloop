import '../../../engine/model/bus_color.dart';

/// One bus driving by on the home screen's road (roadmap 5), as
/// [HomeRoadSchedule] sends it: its look, which way it drives, the track
/// across the road it keeps, its speed, and when it set off.
final class HomeRoadBus {
  const HomeRoadBus({
    required this.color,
    required this.length,
    required this.east,
    required this.wheels,
    required this.speed,
    required this.born,
  });

  final BusColor color;

  /// Length in tiles.
  final int length;

  /// Drives east (left to right) if true, else west.
  final bool east;

  /// Bottom of its wheels, in pixels below the road's top edge: its track.
  final double wheels;

  /// Pixels per second.
  final double speed;

  /// Seconds on the clock when it set off, off the screen.
  final double born;

  /// Pixels driven at [time] since it set off.
  double run(double time) => speed * (time - born);
}
