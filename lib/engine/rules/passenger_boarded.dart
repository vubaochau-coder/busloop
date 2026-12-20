part of 'board_event.dart';

/// The curb passenger of [column] got on the bus in [bay].
final class PassengerBoarded extends BoardEvent {
  const PassengerBoarded({
    required this.busId,
    required this.bay,
    required this.column,
    required this.color,
  });

  final int busId;
  final int bay;
  final int column;
  final BusColor color;

  @override
  String toString() => 'PassengerBoarded(column $column -> bus $busId)';
}
