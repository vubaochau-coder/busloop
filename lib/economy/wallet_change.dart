import 'package:equatable/equatable.dart';

import '../data/inventory.dart';
import '../engine/commands/booster_kind.dart';

/// One change to the coins and boosters, made through the [Wallet]
/// (`wallet.dart`): coins and boosters added (positive) or spent
/// (negative), unlock gifts marked as given, and deliveries from outside
/// marked as received.
final class WalletChange extends Equatable {
  const WalletChange({
    this.coins = 0,
    this.boosters = const {},
    this.gifted = const {},
    this.received = const {},
  });

  /// Coins added, or spent when negative.
  final int coins;

  /// Boosters added by kind, or used when negative.
  final Map<BoosterKind, int> boosters;

  /// Boosters whose unlock gift is given with this change.
  final Set<BoosterKind> gifted;

  /// Deliveries added with this change: how many of each source are
  /// received once it is saved (counted up only).
  final Map<String, int> received;

  bool get isEmpty =>
      coins == 0 &&
      boosters.values.every((n) => n == 0) &&
      gifted.isEmpty &&
      received.isEmpty;

  /// [inventory] after this change, or `null` when it would leave the
  /// coins or a booster below 0, or count a delivery down (nothing changes
  /// then).
  Inventory? applyTo(Inventory inventory) {
    for (final e in received.entries) {
      if (e.value < inventory.receivedOf(e.key)) return null;
    }
    final coins = inventory.coins + this.coins;
    if (coins < 0) return null;
    final counts = {...inventory.boosters};
    for (final e in boosters.entries) {
      final count = inventory.countOf(e.key) + e.value;
      if (count < 0) return null;
      counts[e.key] = count;
    }
    return inventory.copyWith(
      coins: coins,
      boosters: counts,
      gifted: {...inventory.gifted, ...gifted},
      received: {...inventory.received, ...received},
    );
  }

  @override
  List<Object?> get props => [
    coins,
    [for (final kind in BoosterKind.values) boosters[kind] ?? 0],
    [for (final kind in BoosterKind.values) gifted.contains(kind)],
    [for (final e in received.entries) '${e.key}=${e.value}']..sort(),
  ];
}
