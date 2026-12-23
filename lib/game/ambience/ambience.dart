import 'day_phase.dart';
import 'weather.dart';

/// The time of day and the weather the home screen and the level are
/// drawn in (roadmap 6.2). Picked from the player's local clock: the phase
/// follows the hour, the weather is rolled once per three hours from the
/// date, so it stays the same between screens and changes during the day.
/// The player may fix either one in the settings.
/// Only the ground and the sky change: buses and passengers keep their
/// colors.
final class Ambience {
  const Ambience(this.phase, this.weather);

  /// The scene as drawn: a clear day.
  static const clearDay = Ambience(DayPhase.day, Weather.clear);

  final DayPhase phase;
  final Weather weather;

  /// Hours that share one weather roll.
  static const weatherHours = 3;

  /// The ambience at [local] time, unless the player fixed the [phase] or
  /// the [weather] (roadmap 6.2); a fixed snow falls in any month.
  static Ambience at(DateTime local, {DayPhase? phase, Weather? weather}) =>
      Ambience(
        phase ?? DayPhase.ofHour(local.hour),
        weather ?? weatherAt(local),
      );

  /// Clear 60% of the time; rain 20%; snow 20% in December to February,
  /// clear the rest of the year.
  static Weather weatherAt(DateTime local) {
    final roll =
        _hash(
          local.year * 10000 + local.month * 100 + local.day,
          local.hour ~/ weatherHours,
        ) %
        100;
    if (roll < 60) return Weather.clear;
    if (roll < 80) return Weather.rain;
    final winter = local.month == 12 || local.month <= 2;
    return winter ? Weather.snow : Weather.clear;
  }

  /// A small integer mix of [a] and [b], the same on every device.
  static int _hash(int a, int b) {
    var h = (a * 73856093) ^ (b * 19349663);
    h = (h ^ (h >> 13)) * 0x5bd1e995;
    h &= 0x7fffffff;
    return h ^ (h >> 15);
  }

  @override
  bool operator ==(Object other) =>
      other is Ambience && other.phase == phase && other.weather == weather;

  @override
  int get hashCode => Object.hash(phase, weather);

  @override
  String toString() => 'Ambience(${phase.name}, ${weather.name})';
}
