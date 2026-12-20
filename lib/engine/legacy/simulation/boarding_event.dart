/// One passenger boarding: [busId] took the curb passenger of [column].
/// Only recorded when `World.recordBoardings` is on, for the game to draw
/// the jump and play its sound.
final class BoardingEvent {
  const BoardingEvent({required this.busId, required this.column});

  final int busId;

  /// Index of the column in `World.columns`.
  final int column;
}
