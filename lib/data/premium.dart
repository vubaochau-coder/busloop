import 'package:equatable/equatable.dart';

/// Purchases (roadmap 3.3, `busloop_premium_v1`).
final class Premium extends Equatable {
  const Premium({
    this.adsRemoved = false,
    this.unclaimedPacks = 0,
    this.coinsDue = false,
  });

  /// Reads `{"v":1,...}`; `null` when unreadable. Saves from before the
  /// Premium coins have no `coinsDue` (none due).
  static Premium? fromJson(Map<String, Object?> json) {
    final adsRemoved = json['adsRemoved'];
    final packs = json['unclaimedPacks'];
    final coinsDue = json['coinsDue'] ?? false;
    if (json['v'] != 1 || adsRemoved is! bool || coinsDue is! bool) {
      return null;
    }
    if (packs is! int || packs < 0) return null;
    return Premium(
      adsRemoved: adsRemoved,
      unclaimedPacks: packs,
      coinsDue: coinsDue,
    );
  }

  /// The Premium pack was bought: no interstitials, the VIP bay.
  final bool adsRemoved;

  /// Booster packs paid for but not added to the inventory yet (saved so a
  /// purchase is never lost if the app closes in between).
  final int unclaimedPacks;

  /// The coins given with Premium are not in the inventory yet (set when
  /// Premium is bought, not when a purchase is restored).
  final bool coinsDue;

  Premium copyWith({bool? adsRemoved, int? unclaimedPacks, bool? coinsDue}) =>
      Premium(
        adsRemoved: adsRemoved ?? this.adsRemoved,
        unclaimedPacks: unclaimedPacks ?? this.unclaimedPacks,
        coinsDue: coinsDue ?? this.coinsDue,
      );

  Map<String, Object?> toJson() => {
    'v': 1,
    'adsRemoved': adsRemoved,
    'unclaimedPacks': unclaimedPacks,
    'coinsDue': coinsDue,
  };

  @override
  List<Object?> get props => [adsRemoved, unclaimedPacks, coinsDue];
}
