import 'package:equatable/equatable.dart';

import 'challenge_cup.dart';

/// One month of daily challenges (roadmap 9): which days are solved, which
/// one is today and which one the Play button plays.
final class ChallengeMonth extends Equatable {
  const ChallengeMonth({
    required this.year,
    required this.month,
    required this.today,
    this.solved = const {},
    this.closed = false,
  });

  final int year;

  /// 1 to 12.
  final int month;

  /// Today's day of the month; past the last day for a month gone by.
  final int today;

  /// The days of the month solved, 1 to [days].
  final Set<int> solved;

  /// The phone's date is before a day already solved (set back): nothing
  /// to play until that day has passed.
  final bool closed;

  /// Days in the month.
  int get days => DateTime.utc(year, month + 1, 0).day;

  /// Weekday of the 1st, Monday 0 to Sunday 6.
  int get firstWeekday => DateTime.utc(year, month).weekday - 1;

  int get stars => solved.length;

  ChallengeCup get cup => ChallengeCup.of(stars, days);

  bool isSolved(int day) => solved.contains(day);

  /// A day still to come.
  bool isLocked(int day) => day > today;

  /// The day to play: today if not solved yet, else the last day before it
  /// in the month that is not; `null` when every day up to today is solved.
  int? get target {
    if (closed) return null;
    for (var day = today < days ? today : days; day >= 1; day--) {
      if (!solved.contains(day)) return day;
    }
    return null;
  }

  /// Today is still to solve (the red dot on the home screen).
  bool get todayOpen => !closed && today <= days && !solved.contains(today);

  @override
  List<Object?> get props => [year, month, today, solved, closed];
}
