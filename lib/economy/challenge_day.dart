import 'package:equatable/equatable.dart';

import 'daily_challenges.dart';

/// One day of the daily challenge being played (roadmap 9).
final class ChallengeDay extends Equatable {
  const ChallengeDay({
    required this.year,
    required this.month,
    required this.day,
    this.catchUp = false,
  });

  final int year;
  final int month;

  /// Day of the month.
  final int day;

  /// A missed day played later, not today's.
  final bool catchUp;

  /// The level this day plays.
  int get levelNumber => DailyChallenges.levelNumberOf(year, month, day);

  DateTime get date => DateTime(year, month, day);

  @override
  List<Object?> get props => [year, month, day, catchUp];
}
