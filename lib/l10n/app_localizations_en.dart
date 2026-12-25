// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Level $level';
  }

  @override
  String get boosterCrane => 'Crane';

  @override
  String get boosterRecolor => 'Recolor';

  @override
  String get boosterCraneHelp =>
      'Pick any bus in the lot and lift it straight to the station. Needs a free bay.';

  @override
  String get boosterRecolorHelp =>
      'Swaps the colors of the buses in the lot (only between buses of the same length).';

  @override
  String get boosterNeedFreeBay => 'You need a free bay to use the crane.';

  @override
  String get boosterNeedTwoBuses => 'You need at least 2 buses in the lot.';

  @override
  String get notEnoughCoins => 'Not enough coins.';

  @override
  String get adNotReady =>
      'The ad isn\'t ready yet. Try again in a few minutes.';

  @override
  String get pickBusToCrane => 'Tap a bus in the lot to lift it';

  @override
  String get cancel => 'Cancel';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopTabDeals => 'Deals';

  @override
  String get shopTabBoosters => 'Boosters';

  @override
  String get shopTabBuses => 'Buses';

  @override
  String get shopTabPassengers => 'Passengers';

  @override
  String get shopNotAvailableHere =>
      'The shop isn\'t available on this device.';

  @override
  String get shopBoosterPack => 'Booster pack';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters of each booster + $coins coins';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail => 'No ads between levels + 1 VIP bay';

  @override
  String get shopOwned => 'Owned';

  @override
  String get shopActive => 'Active';

  @override
  String get shopAdPrivacy => 'Ad privacy';

  @override
  String get shopThanks => 'Thank you for your support!';

  @override
  String get shopPending => 'Payment pending. You\'ll get it once it\'s done.';

  @override
  String get shopFailed => 'The purchase didn\'t go through. Try again later.';

  @override
  String get shopNotReady => 'The shop isn\'t ready yet.';

  @override
  String get shopComingSoon => 'Coming soon';

  @override
  String get shopComingSoonNote =>
      'Some items aren\'t on sale yet. Check back later!';

  @override
  String get shopBack => 'Back';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Combo x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Weekly deal';

  @override
  String get winTitle => 'You win!';

  @override
  String get winSubtitle => 'Every passenger is on their way.';

  @override
  String get winDoubleCoins => 'Double coins';

  @override
  String get winNext => 'Next level';

  @override
  String get jamTitle => 'Traffic jam!';

  @override
  String get jamBody =>
      'The station is full and no bus there can take the passengers at the curb.\nRevive: the station gets 1 more bay.';

  @override
  String jamStationMax(int bays) {
    return 'The station already has $bays bays.';
  }

  @override
  String get jamRevive => 'Revive';

  @override
  String get jamOrUseBooster => 'or use a booster below';

  @override
  String get jamRestart => 'Play again';

  @override
  String get restartTitle => 'Play this level again?';

  @override
  String get restartBody =>
      'The level starts over. Boosters and coins spent are not returned.';

  @override
  String unlockTitle(String name) {
    return 'New booster: $name';
  }

  @override
  String get unlockHoldHint =>
      'Press and hold a booster button to read this again.';

  @override
  String unlockGift(int count) {
    return 'A gift of $count free uses.';
  }

  @override
  String get unlockPlay => 'Play';

  @override
  String get gameFull => 'FULL!';

  @override
  String gameCombo(int count) {
    return 'COMBO x$count!';
  }

  @override
  String get gameRoadFull => 'Road full!';

  @override
  String get gameStationFull => 'Station full!';

  @override
  String homePlay(int level) {
    return 'Play · Level $level';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSound => 'Sound effects';

  @override
  String get settingsSoundOff => 'Mute sound effects';

  @override
  String get settingsSoundOn => 'Turn sound effects on';

  @override
  String get settingsMusic => 'Music';

  @override
  String get settingsMusicOff => 'Mute music';

  @override
  String get settingsMusicOn => 'Turn music on';

  @override
  String get settingsDone => 'Done';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Phone language';

  @override
  String get hudHome => 'Home';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Buy once, keep it forever.';

  @override
  String get premiumBenefitsLink => 'What do I get?';

  @override
  String get premiumBenefitVip => 'VIP bay: one more bay in every level';

  @override
  String get premiumBenefitNoAds => 'No ads between levels';

  @override
  String get premiumBenefitRewarded =>
      'Bonus ads only when you choose to watch';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Get $coins coins right away';
  }

  @override
  String get boosterHelpTitle => 'Boosters';

  @override
  String get boosterHelpOk => 'Got it';

  @override
  String get dailyTitle => 'Daily reward';

  @override
  String get dailySubtitle =>
      'A gift every day, the best on day 7. Miss a day and it starts over at day 1.';

  @override
  String dailyDay(int day) {
    return 'Day $day';
  }

  @override
  String get dailyClaim => 'Claim';

  @override
  String get dailyDouble => 'Claim x2';

  @override
  String get dailyComeBack => 'Come back tomorrow for the next gift.';

  @override
  String get updateReadyTitle => 'New version!';

  @override
  String get updateReadyBody => 'A new version has been downloaded.';

  @override
  String get updateReadyNote =>
      'Restart the game to install it. Your progress is kept.';

  @override
  String get updateRestart => 'Restart';

  @override
  String get updateLater => 'Later';

  @override
  String get settingsBusEffects => 'Bus effects';

  @override
  String get settingsScenery => 'Scenery';

  @override
  String get sceneryAuto => 'Auto';

  @override
  String get sceneryTime => 'Time of day';

  @override
  String get sceneryWeather => 'Weather';

  @override
  String get sceneryDay => 'Day';

  @override
  String get sceneryDusk => 'Dusk';

  @override
  String get sceneryNight => 'Night';

  @override
  String get sceneryClear => 'Clear';

  @override
  String get scenerySnow => 'Snow';

  @override
  String get sceneryAutoHint =>
      'Auto follows your phone\'s clock; the weather changes every few hours.';

  @override
  String get challengeTitle => 'Daily challenge';

  @override
  String challengeHud(String date) {
    return 'Challenge $date';
  }

  @override
  String challengePlay(int day) {
    return 'Play · Day $day';
  }

  @override
  String get challengeDone => 'Challenge complete';

  @override
  String get challengeToday => 'Today';

  @override
  String get challengeLegendDone => 'Done';

  @override
  String get challengeLegendMissed => 'Missed, play it later';

  @override
  String get challengeLegendLocked => 'Not yet';

  @override
  String get challengeHint =>
      'Play missed days of the month to fill it with stars and win the gold cup!';

  @override
  String get challengeBack => 'Calendar';

  @override
  String get cupsTitle => 'Cup collection';

  @override
  String get cupGold => 'Gold';

  @override
  String get cupSilver => 'Silver';

  @override
  String get cupBronze => 'Bronze';

  @override
  String get cupsPlaying => 'In progress';

  @override
  String get cupsFull => 'A star every day!';

  @override
  String get mechanicNew => 'New mechanic';

  @override
  String get hiddenBusTitle => 'Mystery bus';

  @override
  String get hiddenBusHelp => 'A gray bus with a ? hides its color.';

  @override
  String get hiddenBusHint =>
      'Clear the way in front of it and it shows its color. Then tap it like any other bus.';

  @override
  String get lockedBusTitle => 'Locked bus';

  @override
  String get lockedBusHelp => 'A bus in chains won\'t move.';

  @override
  String get lockedBusHint =>
      'One passenger holds its key over their head. When they get on a bus, the key opens the lock.';

  @override
  String get jamLockedBody =>
      'Every bus that can drive out is locked, and nobody can get on to bring a key.\nUse the Crane to lift a locked bus, or play again.';

  @override
  String get barrierTitle => 'Barrier';

  @override
  String get barrierHelp =>
      'A red and white barrier stops every bus behind it.';

  @override
  String get barrierHint =>
      'One passenger holds a card over their head. When they get on a bus, the card opens the barrier of its color.';

  @override
  String get jamBarredBody =>
      'Every bus that could drive out is stuck behind a barrier, and nobody can get on to bring a card.\nUse the Crane to lift a bus past it, or play again.';

  @override
  String get skinCity => 'City';

  @override
  String get skinRocket => 'Rocket';

  @override
  String get skinRaceCar => 'Race car';

  @override
  String get shopSkinWorn => 'In use';

  @override
  String get shopSkinWear => 'Use';

  @override
  String get shopSkinOwned => 'Owned';

  @override
  String get skinClassic => 'Classic';

  @override
  String get skinAstronaut => 'Astronaut';

  @override
  String get skinRacer => 'Racer';

  @override
  String challengeLocked(int level) {
    return 'Daily challenge opens at level $level';
  }
}
