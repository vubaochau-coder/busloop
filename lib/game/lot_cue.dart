/// Moments of play the screen answers with a sound or a vibration.
enum LotCue {
  /// A tap sent a bus to the station.
  tap,

  /// A tap was refused: the bus is blocked or the station is full.
  refused,

  /// A passenger boarded a bus.
  board,

  /// A full bus drives off.
  busFull,
}
