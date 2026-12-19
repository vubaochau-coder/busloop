/// What happened when the player tapped a depot lane.
enum TapResult {
  /// The front bus left for the loop.
  accepted,

  /// The level is over.
  notPlaying,

  /// The lane has no bus (or does not exist).
  laneEmpty,

  /// The loop already has `maxLoopBuses` buses: the tap does nothing.
  loopFull,
}
