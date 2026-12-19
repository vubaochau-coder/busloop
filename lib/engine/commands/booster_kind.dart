/// The boosters (roadmap 4.7). The order is fixed: it is stored.
enum BoosterKind {
  /// Every passenger at the curb leaves the board ("Hốt Hàng Đáy").
  clearCurb,

  /// One more place on the loop until the end of the level ("+1 Xe Vòng").
  extraLoopPlace,

  /// The waiting buses are shuffled between the lanes ("Xáo Làn").
  shuffleLanes,
}
