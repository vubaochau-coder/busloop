import 'package:equatable/equatable.dart';

import '../engine/commands/booster_kind.dart';

/// Coins and boosters (roadmap 3.3, `busloop_inventory_v1`).
final class Inventory extends Equatable {
  const Inventory({
    this.coins = 0,
    this.boosters = const {},
    this.gifted = const {},
    this.received = const {},
  });

  /// Reads `{"v":1,...}`; `null` when unreadable. Boosters are stored by
  /// [BoosterKind] name.
  static Inventory? fromJson(Map<String, Object?> json) {
    final coins = json['coins'];
    final boosters = json['boosters'];
    final gifted = json['gifted'];
    if (json['v'] != 1 || coins is! int || boosters is! Map) return null;
    if (gifted is! List) return null;
    final received = json['received'] ?? const <String, Object?>{};
    if (received is! Map) return null;
    return Inventory(
      coins: coins,
      boosters: {
        for (final kind in BoosterKind.values)
          if (boosters[kind.name] case final int count) kind: count,
      },
      gifted: {
        for (final kind in BoosterKind.values)
          if (gifted.contains(kind.name)) kind,
      },
      received: {
        for (final e in received.entries)
          if (e.key is String && e.value is int)
            e.key as String: e.value as int,
      },
    );
  }

  final int coins;

  /// Boosters owned, by kind (missing = 0).
  final Map<BoosterKind, int> boosters;

  /// Boosters whose unlock gift was already given.
  final Set<BoosterKind> gifted;

  /// How many of each thing delivered from outside (a Play Store product)
  /// were already added, by source. Saved with the coins, so adding a
  /// delivery and noting it are one save: never twice, never lost.
  final Map<String, int> received;

  int receivedOf(String source) => received[source] ?? 0;

  int countOf(BoosterKind kind) => boosters[kind] ?? 0;

  Inventory copyWith({
    int? coins,
    Map<BoosterKind, int>? boosters,
    Set<BoosterKind>? gifted,
    Map<String, int>? received,
  }) => Inventory(
    coins: coins ?? this.coins,
    boosters: boosters ?? this.boosters,
    gifted: gifted ?? this.gifted,
    received: received ?? this.received,
  );

  /// A copy with [delta] more boosters of [kind] (never below 0).
  Inventory withBooster(BoosterKind kind, int delta) {
    final count = countOf(kind) + delta;
    return copyWith(boosters: {...boosters, kind: count < 0 ? 0 : count});
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'coins': coins,
    'boosters': {for (final e in boosters.entries) e.key.name: e.value},
    'gifted': [for (final kind in gifted) kind.name],
    'received': received,
  };

  @override
  List<Object?> get props => [
    coins,
    [for (final kind in BoosterKind.values) countOf(kind)],
    [for (final kind in BoosterKind.values) gifted.contains(kind)],
    [
      for (final e in received.entries)
        if (e.value != 0) '${e.key}=${e.value}',
    ]..sort(),
  ];
}
