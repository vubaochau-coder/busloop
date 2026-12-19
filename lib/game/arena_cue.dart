/// Moments of play the screen answers with a sound or a vibration.
enum ArenaCue {
  /// A tap sent a bus to the loop.
  tap,

  /// A tap was refused (the loop is full or the lane is empty).
  refused,

  /// A passenger boarded a bus.
  board,

  /// A bus is full and heads for the exit.
  busFull,
}
