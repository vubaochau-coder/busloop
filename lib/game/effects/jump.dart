import '../../engine/model/bus_color.dart';

/// A passenger drawn jumping from the curb of [column] onto bus [busId].
final class Jump {
  Jump({required this.busId, required this.column, required this.color});

  final int busId;
  final int column;
  final BusColor color;

  /// Seconds since the jump started.
  double age = 0;
}
