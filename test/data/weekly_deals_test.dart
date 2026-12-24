import 'package:busloop/data/weekly_deals.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the weekly pack survives a round trip through JSON', () {
    const deals = WeeklyDeals(boughtWeek: 2973);
    expect(WeeklyDeals.fromJson(deals.toJson()), deals);
    expect(
      WeeklyDeals.fromJson(const WeeklyDeals().toJson()),
      const WeeklyDeals(),
    );
  });

  test('an unreadable value gives null', () {
    expect(WeeklyDeals.fromJson({'v': 2, 'boughtWeek': 1}), isNull);
    expect(WeeklyDeals.fromJson({'v': 1, 'boughtWeek': 'x'}), isNull);
  });
}
