import 'package:busloop/data/daily_reward.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('daily rewards survive JSON', () {
    const daily = DailyReward(lastDay: 20809, claims: 9);
    expect(DailyReward.fromJson(daily.toJson()), daily);
    expect(DailyReward.fromJson(const DailyReward().toJson()), isNotNull);
  });

  test('unreadable daily rewards are refused', () {
    expect(DailyReward.fromJson({'v': 1, 'claims': -1}), isNull);
    expect(DailyReward.fromJson({'v': 1, 'claims': 2, 'lastDay': '1'}), isNull);
    expect(DailyReward.fromJson({'v': 2, 'claims': 2}), isNull);
  });
}
