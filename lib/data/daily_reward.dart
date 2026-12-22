import 'package:equatable/equatable.dart';

/// Daily rewards claimed (roadmap 10, `busloop_daily_v1`).
final class DailyReward extends Equatable {
  const DailyReward({this.lastDay, this.claims = 0});

  /// Reads `{"v":1,...}`; `null` when unreadable.
  static DailyReward? fromJson(Map<String, Object?> json) {
    final lastDay = json['lastDay'];
    final claims = json['claims'];
    if (json['v'] != 1 || claims is! int || claims < 0) return null;
    if (lastDay != null && lastDay is! int) return null;
    return DailyReward(lastDay: lastDay as int?, claims: claims);
  }

  /// The calendar day of the last claim, in days since 1970-01-01 on the
  /// phone's own calendar; `null` before the first claim.
  final int? lastDay;

  /// Rewards claimed in a row up to [lastDay] (the streak); the next one
  /// is day `claims % 7 + 1`, or day 1 again after a missed day.
  final int claims;

  Map<String, Object?> toJson() => {
    'v': 1,
    'lastDay': lastDay,
    'claims': claims,
  };

  @override
  List<Object?> get props => [lastDay, claims];
}
