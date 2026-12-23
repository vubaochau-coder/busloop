import '../../../engine/model/bus_color.dart';

/// One bus driving by on the home screen's road (roadmap 5): its look,
/// which way it drives, how far down the road it keeps and how fast it
/// goes. Each bus keeps its own speed and its own place across the road,
/// so the faster ones overtake the slower ones, nearer the viewer or
/// farther away.
final class HomeRoadBus {
  const HomeRoadBus(
    this.color,
    this.length, {
    required this.east,
    required this.wheels,
    required this.speed,
    required this.start,
  });

  final BusColor color;

  /// Length in tiles.
  final int length;

  /// Drives east (left to right) if true, else west.
  final bool east;

  /// Bottom of its wheels, in pixels below the road's top edge.
  final double wheels;

  /// Pixels per second.
  final double speed;

  /// Where it is at time 0, as a share of the round.
  final double start;

  /// How far it has driven at [time] seconds, in pixels, on a round of
  /// [span] pixels (the screen and the room to come in and go out): grows
  /// forever, so that the wheels can turn with it; take it modulo [span]
  /// to place the bus on the screen.
  double run(double span, double time) => start * span + speed * time;
}
