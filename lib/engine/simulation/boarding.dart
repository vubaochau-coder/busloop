import '../model/bus.dart';
import '../model/bus_state.dart';
import '../model/column.dart';
import 'boarding_event.dart';
import 'world.dart';

/// Passengers at the curb board buses driving past (roadmap 4.4).
///
/// A looping bus with free seats takes the passenger of its color at a curb
/// under its body, at most one every `boardIntervalTicks`; with several such
/// curbs it takes the one nearest its front. Buses are served in tap order.
/// Boarding is instant in the engine; the jump is only drawn.
final class Boarding {
  const Boarding();

  void apply(World world) {
    for (final bus in world.active) {
      if (bus.state != BusState.looping || bus.isFull) continue;
      if (bus.boardCooldown > 0) bus.boardCooldown--;
      if (bus.boardCooldown > 0) continue;
      final column = pick(world, bus);
      if (column == null) continue;
      column.takeCurbPassenger();
      bus.passengerCount++;
      world.remaining[bus.color] = world.remaining[bus.color]! - 1;
      bus.boardCooldown = world.config.boardIntervalTicks;
      if (world.recordBoardings) {
        world.boardings.add(
          BoardingEvent(busId: bus.id, column: world.columns.indexOf(column)),
        );
      }
    }
  }

  /// The column whose curb passenger [bus] would take now, if any.
  Column? pick(World world, Bus bus) {
    Column? best;
    var bestDistance = world.config.busLength;
    for (final column in world.columns) {
      final passenger = column.curbPassenger;
      if (passenger == null || passenger.color != bus.color) continue;
      final distance = world.layout.distanceAhead(column.curbS, bus.s);
      if (distance >= bestDistance) continue;
      best = column;
      bestDistance = distance;
    }
    return best;
  }
}
