part of 'board_event.dart';

/// The station gained a bay (booster or revive); it now has [bayCount].
final class BayAdded extends BoardEvent {
  const BayAdded(this.bayCount);

  final int bayCount;

  @override
  String toString() => 'BayAdded($bayCount)';
}
