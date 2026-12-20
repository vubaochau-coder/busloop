/// Where a bus that left the lot is, on screen.
enum BusPhase {
  /// Still drawn in the lot, waiting for its turn to start.
  waiting,

  /// Driving along the road to the gate beside its bay.
  driving,

  /// Stopped at the gate until its bay and the road in front are clear.
  atGate,

  /// Turning from the gate into its bay.
  entering,

  /// Carried by the crane straight to its bay.
  lifting,

  /// Standing in its bay.
  parked,

  /// Full, backing out and driving off.
  leaving,

  /// Off screen.
  gone,
}
