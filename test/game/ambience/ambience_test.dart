import 'package:busloop/game/ambience/ambience.dart';
import 'package:busloop/game/ambience/day_phase.dart';
import 'package:busloop/game/ambience/weather.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the phase follows the local hour', () {
    final phases = [for (var h = 0; h < 24; h++) DayPhase.ofHour(h)];
    expect(phases.sublist(0, 5), everyElement(DayPhase.night));
    expect(phases.sublist(5, 7), everyElement(DayPhase.dusk));
    expect(phases.sublist(7, 17), everyElement(DayPhase.day));
    expect(phases.sublist(17, 19), everyElement(DayPhase.dusk));
    expect(phases.sublist(19), everyElement(DayPhase.night));
    expect(Ambience.at(DateTime(2026, 7, 1, 21)).phase, DayPhase.night);
  });

  test('the weather holds for three hours and is the same every time', () {
    for (var day = 1; day <= 28; day++) {
      for (var block = 0; block < 8; block++) {
        final first = Ambience.weatherAt(DateTime(2027, 1, day, block * 3));
        for (var h = 1; h < 3; h++) {
          final at = DateTime(2027, 1, day, block * 3 + h, 59);
          expect(Ambience.weatherAt(at), first);
        }
      }
    }
  });

  test('mostly clear, some rain; snow only in December to February', () {
    for (var month = 1; month <= 12; month++) {
      final count = {for (final w in Weather.values) w: 0};
      for (var day = 1; day <= 28; day++) {
        for (var hour = 0; hour < 24; hour += 3) {
          final w = Ambience.weatherAt(DateTime(2026, month, day, hour));
          count[w] = count[w]! + 1;
        }
      }
      final total = 28 * 8;
      final winter = month == 12 || month <= 2;
      expect(count[Weather.rain]! / total, inInclusiveRange(0.1, 0.32));
      if (winter) {
        expect(count[Weather.snow]! / total, inInclusiveRange(0.1, 0.32));
      } else {
        expect(count[Weather.snow], 0, reason: 'month $month');
      }
      expect(count[Weather.clear]! / total, greaterThan(0.45));
    }
  });

  test('ambiences compare by value', () {
    expect(const Ambience(DayPhase.day, Weather.clear), Ambience.clearDay);
    expect(
      const Ambience(DayPhase.night, Weather.snow),
      isNot(Ambience.clearDay),
    );
  });

  test('a fixed phase or weather wins over the clock, snow in any month', () {
    final july = DateTime(2026, 7, 1, 12);
    expect(
      Ambience.at(july, phase: DayPhase.night, weather: Weather.snow),
      const Ambience(DayPhase.night, Weather.snow),
    );
    expect(Ambience.at(july, weather: Weather.rain).phase, DayPhase.day);
    expect(
      Ambience.at(DateTime(2026, 7, 1, 22), phase: DayPhase.day).phase,
      DayPhase.day,
    );
  });
}
