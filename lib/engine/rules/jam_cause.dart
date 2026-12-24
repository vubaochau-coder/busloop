/// Why a level is jammed (roadmap 4.4, 4.12), for the jam card.
enum JamCause {
  /// Every bay is taken and no curb passenger fits a parked bus.
  stationFull,

  /// Bays are free, but every bus that could drive out is locked and
  /// nobody can get on to bring a key.
  locked,

  /// Bays are free, but every bus without a lock is stuck behind a barrier
  /// and nobody can get on to bring a card.
  barred,
}
