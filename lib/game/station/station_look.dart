import '../../engine/model/station.dart';
import 'bay_lock.dart';

/// What the station shows on each of its [Station.maxBays] places
/// (roadmap 4.10): open bays, locked bays with their price (or an ad when
/// the player is short of coins), the VIP bay with a crown.
final class StationLook {
  const StationLook({
    required this.openBays,
    required this.limit,
    required this.vipBay,
    this.price = 100,
    this.byAd = false,
  });

  /// Bays shown open, from the left.
  final int openBays;

  /// Bays the level may open, locked bays included.
  final int limit;

  /// The open place drawn as the VIP bay, or null without Premium.
  final int? vipBay;

  /// Coins to open a locked bay.
  final int price;

  /// Whether a locked bay is opened with an ad (short of coins).
  final bool byAd;

  BayLock lockOf(int bay) {
    if (bay < openBays) return BayLock.open;
    if (bay < limit) return BayLock.paid;
    if (vipBay == null && bay == Station.maxBays - 1) return BayLock.premium;
    return BayLock.closed;
  }
}
