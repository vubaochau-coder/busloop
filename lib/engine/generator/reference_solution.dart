import '../math/rng.dart';
import '../model/bus_color.dart';
import '../model/lot.dart';

/// One winning play made up by the generator (roadmap 8.3): the order of
/// taps and the order in which passengers board.
final class ReferenceSolution {
  const ReferenceSolution({required this.taps, required this.boardings});

  /// Simulates a player who keeps at most [conc] buses at the station:
  /// with room, a random free bus drives in; otherwise one passenger boards
  /// a random bus at the station (the earliest bus of that color takes
  /// them), and a full bus leaves.
  factory ReferenceSolution.simulate(Lot lot, int conc, Rng rng) {
    final rest = lot.copy();
    // Color and empty seats of each bus at the simulated station.
    final colors = <BusColor>[];
    final seats = <int>[];
    final taps = <int>[];
    final boardings = <BusColor>[];
    while (!rest.isEmpty || colors.isNotEmpty) {
      while (colors.length < conc && !rest.isEmpty) {
        final free = rest.freeBuses;
        final bus = free[rng.nextInt(free.length)];
        rest.remove(bus);
        taps.add(bus.id);
        colors.add(bus.color);
        seats.add(bus.capacity);
      }
      final color = colors[rng.nextInt(colors.length)];
      final target = colors.indexOf(color);
      seats[target]--;
      boardings.add(color);
      if (seats[target] == 0) {
        colors.removeAt(target);
        seats.removeAt(target);
      }
    }
    return ReferenceSolution(taps: taps, boardings: boardings);
  }

  /// Bus ids in tap order.
  final List<int> taps;

  /// Passenger colors in boarding order.
  final List<BusColor> boardings;
}
