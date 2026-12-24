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
    this.deliveredTokens = const [],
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
    final tokens = json['deliveredTokens'] ?? const <Object?>[];
    if (tokens is! List) return null;
    if (packs is! int || packs < 0 || gifts is! int || gifts < 0) return null;
    return Premium(
      adsRemoved: adsRemoved,
      packsBought: packs,
      premiumCoinGifts: gifts,
      deliveredTokens: tokens.whereType<String>().toList(),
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

  /// The store's ids of the last purchases counted here, oldest first: the
  /// store may report one again until it is finished.
  final List<String> deliveredTokens;

  /// Ids kept: far more than can be unfinished at once (one per product).
  static const _tokensKept = 20;

  /// A copy with the purchase [token] noted as counted.
  Premium withDelivered(String token) {
    final tokens = [...deliveredTokens, token];
    final extra = tokens.length - _tokensKept;
    return copyWith(
      deliveredTokens: extra > 0 ? tokens.sublist(extra) : tokens,
    );
  }

  Premium copyWith({
    bool? adsRemoved,
    int? packsBought,
    int? premiumCoinGifts,
    List<String>? deliveredTokens,
  }) => Premium(
    adsRemoved: adsRemoved ?? this.adsRemoved,
    packsBought: packsBought ?? this.packsBought,
    premiumCoinGifts: premiumCoinGifts ?? this.premiumCoinGifts,
    deliveredTokens: deliveredTokens ?? this.deliveredTokens,
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'adsRemoved': adsRemoved,
    'packsBought': packsBought,
    'premiumCoinGifts': premiumCoinGifts,
    'deliveredTokens': deliveredTokens,
  };

  @override
  List<Object?> get props => [
    adsRemoved,
    packsBought,
    premiumCoinGifts,
    deliveredTokens,
  ];
}
