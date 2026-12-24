/// A kind of bus or obstacle that some levels bring (roadmap 4.9). The
/// first level with one shows a card that explains it, once.
enum Mechanic {
  /// A gray bus with a `?` that shows its color once its way out is clear
  /// (roadmap 4.11).
  hiddenBus,

  /// A bus in chains that stays until the passenger holding its key gets
  /// on a bus (roadmap 4.12).
  lockedBus,

  /// A red and white barrier on a lot edge that stays shut until the
  /// passenger holding its card gets on a bus (roadmap 4.12).
  barrier,
}
