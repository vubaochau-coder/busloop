/// The part of the day the scene shows (roadmap 6.2), from the player's
/// local clock.
enum DayPhase {
  /// 7:00 to 17:00: the scene as drawn.
  day,

  /// 5:00 to 7:00 and 17:00 to 19:00: warm light, an orange sky.
  dusk,

  /// 19:00 to 5:00: dark blue, stars and a moon, lit windows.
  night;

  /// The phase at [hour] (0 to 23).
  static DayPhase ofHour(int hour) {
    if (hour >= 7 && hour < 17) return DayPhase.day;
    if (hour >= 5 && hour < 19) return DayPhase.dusk;
    return DayPhase.night;
  }
}
