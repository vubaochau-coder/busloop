/// One tap of a solution: tap [lane] when the level is at [tick], before
/// the tick is stepped.
final class TapMove {
  const TapMove(this.tick, this.lane);

  final int tick;
  final int lane;

  @override
  String toString() => '$tick:$lane';
}
