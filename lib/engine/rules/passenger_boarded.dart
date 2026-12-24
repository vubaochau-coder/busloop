part of 'board_event.dart';

/// The curb passenger of [column] got on the bus in [bay].
final class PassengerBoarded extends BoardEvent {
  const PassengerBoarded({
    required this.busId,
    required this.bay,
    required this.column,
    required this.color,
    this.key,
    this.card,
  });

  final int busId;
  final int bay;
  final int column;
  final BusColor color;

  /// The key the passenger held, if any (roadmap 4.12).
  final LockKind? key;

  /// The card the passenger held, if any (roadmap 4.12).
  final LockKind? card;

  @override
  String toString() => 'PassengerBoarded(column $column -> bus $busId)';
}
