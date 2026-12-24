import 'package:busloop/data/weekly_deals.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('weekly deals survive a round trip through JSON', () {
    const deals = WeeklyDeals(
      boughtWeek: {BoosterKind.crane: 2973, BoosterKind.recolor: 2970},
    );
    expect(WeeklyDeals.fromJson(deals.toJson()), deals);
    expect(WeeklyDeals.fromJson(const WeeklyDeals().toJson()), isNotNull);
  });

  test('an unreadable value gives null, unknown kinds are skipped', () {
    expect(WeeklyDeals.fromJson({'v': 2, 'boughtWeek': {}}), isNull);
    expect(WeeklyDeals.fromJson({'v': 1, 'boughtWeek': 3}), isNull);
    expect(
      WeeklyDeals.fromJson({
        'v': 1,
        'boughtWeek': {'crane': 5, 'plusBay': 7},
      }),
      const WeeklyDeals(boughtWeek: {BoosterKind.crane: 5}),
    );
  });

  test('buying keeps the other kinds', () {
    const deals = WeeklyDeals(boughtWeek: {BoosterKind.crane: 1});
    expect(deals.bought(BoosterKind.recolor, 2).boughtWeek, {
      BoosterKind.crane: 1,
      BoosterKind.recolor: 2,
    });
  });
}
