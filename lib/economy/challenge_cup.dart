/// The cup a month of daily challenges earns (roadmap 9): bronze at
/// [bronzeStars] stars, silver at [silverStars], gold for a star on every
/// day of the month.
enum ChallengeCup {
  none,
  bronze,
  silver,
  gold;

  static const bronzeStars = 10;
  static const silverStars = 20;

  /// The cup of [stars] stars in a month of [days] days.
  static ChallengeCup of(int stars, int days) {
    if (stars >= days) return gold;
    if (stars >= silverStars) return silver;
    if (stars >= bronzeStars) return bronze;
    return none;
  }
}
