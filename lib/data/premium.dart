import 'package:equatable/equatable.dart';

/// Purchases (roadmap 3.3, `busloop_premium_v1`): what Google Play has
/// delivered, counted up and never down. What the wallet already added is
/// kept with the coins (`Inventory.received`), so that "delivered" minus
/// "received" is what is still to add, and adding it is one save.
final class Premium extends Equatable {
  const Premium({
    this.adsRemoved = false,
    this.packsBought = 0,
    this.premiumCoinGifts = 0,
  });

  /// Reads `{"v":1,...}`; `null` when unreadable.
  ///
  /// Saves from before the counters held what was still to add
  /// (`unclaimedPacks`, `coinsDue`) and nothing was counted as received:
  /// they become the counters, so exactly what was due stays due.
  static Premium? fromJson(Map<String, Object?> json) {
    final adsRemoved = json['adsRemoved'];
    if (json['v'] != 1 || adsRemoved is! bool) return null;
    final oldCoinsDue = json['coinsDue'] ?? false;
    if (oldCoinsDue is! bool) return null;
    final packs = json['packsBought'] ?? json['unclaimedPacks'];
    final gifts = json['premiumCoinGifts'] ?? (oldCoinsDue ? 1 : 0);
    if (packs is! int || packs < 0 || gifts is! int || gifts < 0) return null;
    return Premium(
      adsRemoved: adsRemoved,
      packsBought: packs,
      premiumCoinGifts: gifts,
    );
  }

  /// The Premium pack is owned: no interstitials, the VIP bay.
  final bool adsRemoved;

  /// Booster packs Google Play delivered, ever (saved before anything is
  /// added, so a purchase is never lost if the app closes in between).
  final int packsBought;

  /// Times the coins given with Premium were earned: one per Premium
  /// bought (not restored).
  final int premiumCoinGifts;

  Premium copyWith({
    bool? adsRemoved,
    int? packsBought,
    int? premiumCoinGifts,
  }) => Premium(
    adsRemoved: adsRemoved ?? this.adsRemoved,
    packsBought: packsBought ?? this.packsBought,
    premiumCoinGifts: premiumCoinGifts ?? this.premiumCoinGifts,
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'adsRemoved': adsRemoved,
    'packsBought': packsBought,
    'premiumCoinGifts': premiumCoinGifts,
  };

  @override
  List<Object?> get props => [adsRemoved, packsBought, premiumCoinGifts];
}
