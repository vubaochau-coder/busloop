import 'package:equatable/equatable.dart';

import '../engine/commands/booster_kind.dart';

/// What one day of the daily reward gives (roadmap 10).
final class DailyPrize extends Equatable {
  const DailyPrize({this.coins = 0, this.boosters = const {}});

  final int coins;

  /// Boosters given, by kind (missing = 0).
  final Map<BoosterKind, int> boosters;

  /// This prize [factor] times over (2 after watching an ad).
  DailyPrize times(int factor) => DailyPrize(
    coins: coins * factor,
    boosters: {for (final e in boosters.entries) e.key: e.value * factor},
  );

  @override
  List<Object?> get props => [
    coins,
    [for (final kind in BoosterKind.values) boosters[kind] ?? 0],
  ];
}
