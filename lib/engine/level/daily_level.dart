/// The level of each daily challenge (roadmap 9): calendar day `d` (days
/// since 1970-01-01 on the phone's calendar) plays level number
/// [firstLevelNumber] `+ d`, far past any level of the main run, so it gets
/// the hardest difficulty group and a seed searched on the device; every
/// device builds the same level for the same day.
abstract final class DailyLevel {
  /// The level number of day 0.
  static const int firstLevelNumber = 1000000;

  /// The level number that day [day] plays.
  static int levelNumberOf(int day) {
    if (day < 0) throw RangeError.value(day, 'day', 'starts at 0');
    return firstLevelNumber + day;
  }
}
