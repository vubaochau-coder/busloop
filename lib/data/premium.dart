import 'package:equatable/equatable.dart';

/// Purchases (roadmap 3.3, `busloop_premium_v1`).
final class Premium extends Equatable {
  const Premium({this.adsRemoved = false, this.unclaimedPacks = 0});

  /// Reads `{"v":1,...}`; `null` when unreadable.
  static Premium? fromJson(Map<String, Object?> json) {
    final adsRemoved = json['adsRemoved'];
    final packs = json['unclaimedPacks'];
    if (json['v'] != 1 || adsRemoved is! bool) return null;
    if (packs is! int || packs < 0) return null;
    return Premium(adsRemoved: adsRemoved, unclaimedPacks: packs);
  }

  /// The "no ads" pack was bought: no interstitials.
  final bool adsRemoved;

  /// Booster packs paid for but not added to the inventory yet (saved so a
  /// purchase is never lost if the app closes in between).
  final int unclaimedPacks;

  Premium copyWith({bool? adsRemoved, int? unclaimedPacks}) => Premium(
    adsRemoved: adsRemoved ?? this.adsRemoved,
    unclaimedPacks: unclaimedPacks ?? this.unclaimedPacks,
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'adsRemoved': adsRemoved,
    'unclaimedPacks': unclaimedPacks,
  };

  @override
  List<Object?> get props => [adsRemoved, unclaimedPacks];
}
