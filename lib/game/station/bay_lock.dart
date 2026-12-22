/// How a bay place of the station shows (roadmap 4.10).
enum BayLock {
  /// Open: a bus may park there.
  open,

  /// Locked: tapping it opens it for coins or an ad.
  paid,

  /// The VIP bay, for players with the Premium pack: tapping it opens
  /// the shop's Premium offer.
  premium,

  /// Locked for good in this level.
  closed,
}
