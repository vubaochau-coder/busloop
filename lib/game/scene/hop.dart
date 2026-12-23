import '../../engine/model/bus_color.dart';
import 'visual_bus.dart';

/// A passenger jumping from the curb of [column] onto [bus] (roadmap 4.8).
final class Hop {
  Hop({required this.column, required this.color, required this.bus});

  /// Seconds in the air.
  static const double seconds = 0.3;

  final int column;
  final BusColor color;
  final VisualBus bus;

  /// Scene seconds when the passenger left the column, or null while
  /// still standing at the curb.
  double? startedAt;

  bool get started => startedAt != null;

  /// Who jumps: `column * 997` plus their place counted from the back of
  /// the line, the number `PassengerPainter` gives them while they wait,
  /// so that they keep their winter clothes in the air (roadmap 6.2).
  int passenger = 0;

  /// Leaves the column at scene time [now].
  void start(double now, int who) {
    startedAt = now;
    passenger = who;
  }

  /// Share of the jump done at scene time [now], from 0 to 1.
  double progressAt(double now) =>
      ((now - (startedAt ?? now)) / seconds).clamp(0.0, 1.0);
}
