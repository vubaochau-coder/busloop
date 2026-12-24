import 'package:busloop/economy/challenge_cup.dart';
import 'package:busloop/economy/challenge_month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('days and the weekday of the 1st, weeks from Monday', () {
    const december = ChallengeMonth(year: 2026, month: 12, today: 24);
    expect(december.days, 31);
    expect(december.firstWeekday, 1, reason: '1 December 2026 is a Tuesday');
    expect(const ChallengeMonth(year: 2027, month: 2, today: 1).days, 28);
    expect(const ChallengeMonth(year: 2028, month: 2, today: 1).days, 29);
  });

  test('locked days are the ones after today', () {
    const month = ChallengeMonth(year: 2026, month: 12, today: 24);
    expect(month.isLocked(24), isFalse);
    expect(month.isLocked(25), isTrue);
  });

  test('the target skips solved days back to the 1st', () {
    const month = ChallengeMonth(
      year: 2026,
      month: 12,
      today: 3,
      solved: {3, 2},
    );
    expect(month.target, 1);
    expect(
      const ChallengeMonth(
        year: 2026,
        month: 12,
        today: 2,
        solved: {1, 2},
      ).target,
      isNull,
    );
  });

  test('cups: bronze 10, silver 20, gold for every day of the month', () {
    expect(ChallengeCup.of(9, 31), ChallengeCup.none);
    expect(ChallengeCup.of(10, 31), ChallengeCup.bronze);
    expect(ChallengeCup.of(20, 31), ChallengeCup.silver);
    expect(ChallengeCup.of(30, 31), ChallengeCup.silver);
    expect(ChallengeCup.of(31, 31), ChallengeCup.gold);
    expect(ChallengeCup.of(28, 28), ChallengeCup.gold);
  });
}
