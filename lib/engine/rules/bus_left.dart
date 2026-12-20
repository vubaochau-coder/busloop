part of 'board_event.dart';

/// The bus in [bay] filled up and drove off. [combo] counts the buses that
/// filled during the same command: 1 for the first, 2 for the second…
final class BusLeft extends BoardEvent {
  const BusLeft({required this.busId, required this.bay, required this.combo});

  final int busId;
  final int bay;
  final int combo;

  @override
  String toString() => 'BusLeft($busId from $bay, combo $combo)';
}
