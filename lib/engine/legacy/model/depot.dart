import 'bus.dart';
import '../../model/bus_color.dart';
import 'bus_state.dart';

/// The depot: lanes of waiting buses, front first. Only the front bus of a
/// lane can be tapped; the others move up.
final class Depot {
  Depot(List<List<Bus>> lanes)
    : lanes = [for (final lane in lanes) List.of(lane)];

  final List<List<Bus>> lanes;

  /// An independent copy, for the solver to try moves.
  Depot copy() => Depot([
    for (final lane in lanes) [for (final bus in lane) bus.copy()],
  ]);

  /// The front bus of [lane], or `null` when the lane is empty.
  Bus? front(int lane) => lanes[lane].isEmpty ? null : lanes[lane].first;

  /// Removes and returns the front bus of a non-empty [lane].
  Bus takeFront(int lane) => lanes[lane].removeAt(0);

  /// Buses still waiting in all lanes.
  int get busCount => lanes.fold(0, (sum, lane) => sum + lane.length);

  /// Sends away every waiting bus whose color is in [colors]: no passenger
  /// of that color is left (roadmap 4.2).
  void dismiss(Set<BusColor> colors) {
    for (final lane in lanes) {
      for (final bus in lane) {
        if (colors.contains(bus.color)) bus.state = BusState.gone;
      }
      lane.removeWhere((bus) => bus.state == BusState.gone);
    }
  }
}
