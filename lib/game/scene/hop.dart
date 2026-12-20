import '../../engine/model/bus_color.dart';
import 'visual_bus.dart';

/// A passenger jumping from the curb of [column] onto [bus] (roadmap 4.8).
final class Hop {
  Hop({
    required this.column,
    required this.color,
    required this.bus,
    required this.startAt,
  });

  /// Seconds in the air.
  static const double seconds = 0.3;

  final int column;
  final BusColor color;
  final VisualBus bus;
  final double startAt;

  /// Whether the passenger has left the column.
  bool started = false;

  double get landAt => startAt + seconds;
}
