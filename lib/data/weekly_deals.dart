import 'package:equatable/equatable.dart';

import '../engine/commands/booster_kind.dart';

/// Weekly deals bought in the coin shop (roadmap 10, `busloop_shop_v1`).
final class WeeklyDeals extends Equatable {
  const WeeklyDeals({this.boughtWeek = const {}});

  /// Reads `{"v":1,...}`; `null` when unreadable. Weeks are stored by
  /// [BoosterKind] name.
  static WeeklyDeals? fromJson(Map<String, Object?> json) {
    final bought = json['boughtWeek'];
    if (json['v'] != 1 || bought is! Map) return null;
    return WeeklyDeals(
      boughtWeek: {
        for (final kind in BoosterKind.values)
          if (bought[kind.name] case final int week) kind: week,
      },
    );
  }

  /// The week (see `CoinShop.weekOf`) of the last weekly deal bought, by
  /// booster kind; missing = never bought.
  final Map<BoosterKind, int> boughtWeek;

  /// A copy with the deal of [kind] bought in [week].
  WeeklyDeals bought(BoosterKind kind, int week) =>
      WeeklyDeals(boughtWeek: {...boughtWeek, kind: week});

  Map<String, Object?> toJson() => {
    'v': 1,
    'boughtWeek': {for (final e in boughtWeek.entries) e.key.name: e.value},
  };

  @override
  List<Object?> get props => [
    [for (final kind in BoosterKind.values) boughtWeek[kind]],
  ];
}
