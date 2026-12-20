import '../../model/bus_color.dart';
import 'bus_state.dart';

/// One bus, from its depot lane until it drives off the screen.
final class Bus {
  Bus({required this.id, required this.color, required this.capacity});

  /// Stable id in the level: buses are numbered lane by lane from the front.
  final int id;
  final BusColor color;
  final int capacity;

  BusState state = BusState.waiting;

  /// Passengers on board.
  int passengerCount = 0;

  /// Position of the bus front along its current road (entry road, loop or
  /// exit road), in units.
  int s = 0;

  /// Ticks left before the bus can pick up its next passenger.
  int boardCooldown = 0;

  bool get isFull => passengerCount >= capacity;

  /// An independent copy, for the solver to try moves.
  Bus copy() => Bus(id: id, color: color, capacity: capacity)
    ..state = state
    ..passengerCount = passengerCount
    ..s = s
    ..boardCooldown = boardCooldown;
}
