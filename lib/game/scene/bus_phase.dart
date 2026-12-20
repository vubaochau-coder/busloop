/// Where a bus that left the lot is, on screen.
enum BusPhase {
  /// Still drawn in the lot, waiting for its turn to start.
  waiting,

  /// Driving (or carried by the crane) to its bay.
  arriving,

  /// Standing in its bay.
  parked,

  /// Full, backing out and driving off.
  leaving,

  /// Off screen.
  gone,
}
