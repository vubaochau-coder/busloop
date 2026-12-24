import 'package:equatable/equatable.dart';

/// The weekly pack of the coin shop (roadmap 10, `busloop_shop_v1`).
final class WeeklyDeals extends Equatable {
  const WeeklyDeals({this.boughtWeek});

  /// Reads `{"v":1,...}`; `null` when unreadable.
  static WeeklyDeals? fromJson(Map<String, Object?> json) {
    final week = json['boughtWeek'];
    if (json['v'] != 1 || (week != null && week is! int)) return null;
    return WeeklyDeals(boughtWeek: week as int?);
  }

  /// The week (see `CoinShop.weekOf`) the weekly pack was last bought;
  /// `null` before the first one.
  final int? boughtWeek;

  Map<String, Object?> toJson() => {'v': 1, 'boughtWeek': boughtWeek};

  @override
  List<Object?> get props => [boughtWeek];
}
