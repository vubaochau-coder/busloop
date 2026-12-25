import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pt'),
    Locale('ru'),
    Locale('th'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// App name; not translated
  ///
  /// In en, this message translates to:
  /// **'Rumbus'**
  String get appTitle;

  /// Level number in the top bar and on locked boosters
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String hudLevel(int level);

  /// Booster: lifts any bus from the parking lot to the station
  ///
  /// In en, this message translates to:
  /// **'Crane'**
  String get boosterCrane;

  /// Booster: shuffles the colors of the buses in the lot
  ///
  /// In en, this message translates to:
  /// **'Recolor'**
  String get boosterRecolor;

  /// No description provided for @boosterCraneHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick any bus in the lot and lift it straight to the station. Needs a free bay.'**
  String get boosterCraneHelp;

  /// No description provided for @boosterRecolorHelp.
  ///
  /// In en, this message translates to:
  /// **'Swaps the colors of the buses in the lot (only between buses of the same length).'**
  String get boosterRecolorHelp;

  /// No description provided for @boosterNeedFreeBay.
  ///
  /// In en, this message translates to:
  /// **'You need a free bay to use the crane.'**
  String get boosterNeedFreeBay;

  /// No description provided for @boosterNeedTwoBuses.
  ///
  /// In en, this message translates to:
  /// **'You need at least 2 buses in the lot.'**
  String get boosterNeedTwoBuses;

  /// No description provided for @notEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins.'**
  String get notEnoughCoins;

  /// No description provided for @adNotReady.
  ///
  /// In en, this message translates to:
  /// **'The ad isn\'t ready yet. Try again in a few minutes.'**
  String get adNotReady;

  /// No description provided for @pickBusToCrane.
  ///
  /// In en, this message translates to:
  /// **'Tap a bus in the lot to lift it'**
  String get pickBusToCrane;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// Tab of the shop: Premium, the booster pack and the weekly pack. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Deals'**
  String get shopTabDeals;

  /// Tab of the shop: boosters for coins. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Boosters'**
  String get shopTabBoosters;

  /// Tab of the shop: bus skins. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Buses'**
  String get shopTabBuses;

  /// Tab of the shop: passenger skins. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Passengers'**
  String get shopTabPassengers;

  /// No description provided for @shopNotAvailableHere.
  ///
  /// In en, this message translates to:
  /// **'The shop isn\'t available on this device.'**
  String get shopNotAvailableHere;

  /// No description provided for @shopBoosterPack.
  ///
  /// In en, this message translates to:
  /// **'Booster pack'**
  String get shopBoosterPack;

  /// No description provided for @shopBoosterPackDetail.
  ///
  /// In en, this message translates to:
  /// **'{boosters} of each booster + {coins} coins'**
  String shopBoosterPackDetail(int boosters, int coins);

  /// No description provided for @shopRemoveAds.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get shopRemoveAds;

  /// No description provided for @shopRemoveAdsDetail.
  ///
  /// In en, this message translates to:
  /// **'No ads between levels + 1 VIP bay'**
  String get shopRemoveAdsDetail;

  /// No description provided for @shopOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shopOwned;

  /// Tag next to the name of a product the player already owns, such as Premium.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shopActive;

  /// No description provided for @shopAdPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy'**
  String get shopAdPrivacy;

  /// No description provided for @shopThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your support!'**
  String get shopThanks;

  /// No description provided for @shopPending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending. You\'ll get it once it\'s done.'**
  String get shopPending;

  /// No description provided for @shopFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase didn\'t go through. Try again later.'**
  String get shopFailed;

  /// No description provided for @shopNotReady.
  ///
  /// In en, this message translates to:
  /// **'The shop isn\'t ready yet.'**
  String get shopNotReady;

  /// No description provided for @shopComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get shopComingSoon;

  /// No description provided for @shopComingSoonNote.
  ///
  /// In en, this message translates to:
  /// **'Some items aren\'t on sale yet. Check back later!'**
  String get shopComingSoonNote;

  /// No description provided for @shopBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get shopBack;

  /// A coin shop item: boosters of one kind, e.g. x1 Crane
  ///
  /// In en, this message translates to:
  /// **'x{count} {booster}'**
  String shopItemSingle(int count, String booster);

  /// A coin shop item: a cheaper combo of boosters of one kind, e.g. Combo x3 Crane
  ///
  /// In en, this message translates to:
  /// **'Combo x{count} {booster}'**
  String shopItemCombo(int count, String booster);

  /// No description provided for @shopWeeklyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly deal'**
  String get shopWeeklyTitle;

  /// No description provided for @winTitle.
  ///
  /// In en, this message translates to:
  /// **'You win!'**
  String get winTitle;

  /// No description provided for @winSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every passenger is on their way.'**
  String get winSubtitle;

  /// No description provided for @winDoubleCoins.
  ///
  /// In en, this message translates to:
  /// **'Double coins'**
  String get winDoubleCoins;

  /// No description provided for @winNext.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get winNext;

  /// No description provided for @jamTitle.
  ///
  /// In en, this message translates to:
  /// **'Traffic jam!'**
  String get jamTitle;

  /// No description provided for @jamBody.
  ///
  /// In en, this message translates to:
  /// **'The station is full and no bus there can take the passengers at the curb.\nRevive: the station gets 1 more bay.'**
  String get jamBody;

  /// No description provided for @jamStationMax.
  ///
  /// In en, this message translates to:
  /// **'The station already has {bays} bays.'**
  String jamStationMax(int bays);

  /// No description provided for @jamRevive.
  ///
  /// In en, this message translates to:
  /// **'Revive'**
  String get jamRevive;

  /// No description provided for @jamOrUseBooster.
  ///
  /// In en, this message translates to:
  /// **'or use a booster below'**
  String get jamOrUseBooster;

  /// No description provided for @jamRestart.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get jamRestart;

  /// No description provided for @restartTitle.
  ///
  /// In en, this message translates to:
  /// **'Play this level again?'**
  String get restartTitle;

  /// No description provided for @restartBody.
  ///
  /// In en, this message translates to:
  /// **'The level starts over. Boosters and coins spent are not returned.'**
  String get restartBody;

  /// No description provided for @unlockTitle.
  ///
  /// In en, this message translates to:
  /// **'New booster: {name}'**
  String unlockTitle(String name);

  /// Under a booster unlocked card: how to see the booster help again.
  ///
  /// In en, this message translates to:
  /// **'Press and hold a booster button to read this again.'**
  String get unlockHoldHint;

  /// Free uses given with a newly unlocked booster (2 or more)
  ///
  /// In en, this message translates to:
  /// **'A gift of {count} free uses.'**
  String unlockGift(int count);

  /// No description provided for @unlockPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get unlockPlay;

  /// Short shout over a bus that just filled up; keep it very short
  ///
  /// In en, this message translates to:
  /// **'FULL!'**
  String get gameFull;

  /// Shout when several buses fill up from one tap
  ///
  /// In en, this message translates to:
  /// **'COMBO x{count}!'**
  String gameCombo(int count);

  /// Shout when a tapped bus cannot go yet: as many buses already wait on the road as there are bays
  ///
  /// In en, this message translates to:
  /// **'Road full!'**
  String get gameRoadFull;

  /// Shout when a tapped bus cannot go: every bay is taken
  ///
  /// In en, this message translates to:
  /// **'Station full!'**
  String get gameStationFull;

  /// Big button on the home screen
  ///
  /// In en, this message translates to:
  /// **'Play · Level {level}'**
  String homePlay(int level);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings: the sound effects (taps, passengers, wins), not the music
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get settingsSound;

  /// No description provided for @settingsSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Mute sound effects'**
  String get settingsSoundOff;

  /// No description provided for @settingsSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Turn sound effects on'**
  String get settingsSoundOn;

  /// Settings: the background music
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get settingsMusic;

  /// No description provided for @settingsMusicOff.
  ///
  /// In en, this message translates to:
  /// **'Mute music'**
  String get settingsMusicOff;

  /// No description provided for @settingsMusicOn.
  ///
  /// In en, this message translates to:
  /// **'Turn music on'**
  String get settingsMusicOn;

  /// Button closing the settings sheet
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get settingsDone;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language choice: follow the phone language
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languageSystem;

  /// No description provided for @hudHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get hudHome;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// No description provided for @premiumBody.
  ///
  /// In en, this message translates to:
  /// **'Buy once, keep it forever.'**
  String get premiumBody;

  /// No description provided for @premiumBenefitsLink.
  ///
  /// In en, this message translates to:
  /// **'What do I get?'**
  String get premiumBenefitsLink;

  /// No description provided for @premiumBenefitVip.
  ///
  /// In en, this message translates to:
  /// **'VIP bay: one more bay in every level'**
  String get premiumBenefitVip;

  /// No description provided for @premiumBenefitNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads between levels'**
  String get premiumBenefitNoAds;

  /// No description provided for @premiumBenefitRewarded.
  ///
  /// In en, this message translates to:
  /// **'Bonus ads only when you choose to watch'**
  String get premiumBenefitRewarded;

  /// A Premium perk: coins given once when it is bought
  ///
  /// In en, this message translates to:
  /// **'Get {coins} coins right away'**
  String premiumBenefitCoins(int coins);

  /// No description provided for @boosterHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Boosters'**
  String get boosterHelpTitle;

  /// No description provided for @boosterHelpOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get boosterHelpOk;

  /// Title of the daily reward sheet, shown once a day on the home screen
  ///
  /// In en, this message translates to:
  /// **'Daily reward'**
  String get dailyTitle;

  /// Under the daily reward title: one gift a day, best on day 7; a missed day restarts the 7-day round at day 1
  ///
  /// In en, this message translates to:
  /// **'A gift every day, the best on day 7. Miss a day and it starts over at day 1.'**
  String get dailySubtitle;

  /// One day of the 7-day daily reward round
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dailyDay(int day);

  /// Button: take today's daily reward
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get dailyClaim;

  /// Button: watch an ad to take today's daily reward twice over
  ///
  /// In en, this message translates to:
  /// **'Claim x2'**
  String get dailyDouble;

  /// Daily reward sheet once today's gift is claimed
  ///
  /// In en, this message translates to:
  /// **'Come back tomorrow for the next gift.'**
  String get dailyComeBack;

  /// Title of the sheet shown when Google Play has downloaded a new version
  ///
  /// In en, this message translates to:
  /// **'New version!'**
  String get updateReadyTitle;

  /// Sheet body: the new version is downloaded
  ///
  /// In en, this message translates to:
  /// **'A new version has been downloaded.'**
  String get updateReadyBody;

  /// Sheet note: restarting installs it, progress is kept
  ///
  /// In en, this message translates to:
  /// **'Restart the game to install it. Your progress is kept.'**
  String get updateReadyNote;

  /// Button: restart the app into the new version
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get updateRestart;

  /// Link: keep playing, install on the next start
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// Settings row with a switch: headlights, flames, dust and tire marks of driving buses
  ///
  /// In en, this message translates to:
  /// **'Bus effects'**
  String get settingsBusEffects;

  /// Settings row: pick the time of day and weather the game is drawn in
  ///
  /// In en, this message translates to:
  /// **'Scenery'**
  String get settingsScenery;

  /// Scenery choice: follow the phone clock / random weather
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get sceneryAuto;

  /// Scenery group title: time of day
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get sceneryTime;

  /// Scenery group title: weather
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get sceneryWeather;

  /// Time of day choice
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get sceneryDay;

  /// Time of day choice: sunset light
  ///
  /// In en, this message translates to:
  /// **'Dusk'**
  String get sceneryDusk;

  /// Time of day choice
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get sceneryNight;

  /// Weather choice: clear sky
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get sceneryClear;

  /// Weather choice
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get scenerySnow;

  /// Note under the scenery choices
  ///
  /// In en, this message translates to:
  /// **'Auto follows your phone\'s clock; the weather changes every few hours.'**
  String get sceneryAutoHint;

  /// Title of the daily challenge calendar, a new level every day
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get challengeTitle;

  /// Top bar of a daily challenge level, instead of the level number
  ///
  /// In en, this message translates to:
  /// **'Challenge {date}'**
  String challengeHud(String date);

  /// Big button of the daily challenge calendar: play that day of the month
  ///
  /// In en, this message translates to:
  /// **'Play · Day {day}'**
  String challengePlay(int day);

  /// Grey button of the calendar once every day up to today is solved
  ///
  /// In en, this message translates to:
  /// **'Challenge complete'**
  String get challengeDone;

  /// Tiny tag under today's day in the calendar
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get challengeToday;

  /// Calendar legend: a star means the day is solved
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get challengeLegendDone;

  /// Calendar legend: a plain number is a missed day, still playable
  ///
  /// In en, this message translates to:
  /// **'Missed, play it later'**
  String get challengeLegendMissed;

  /// Calendar legend: a lock is a day still to come
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get challengeLegendLocked;

  /// Hint on the calendar about the monthly cups
  ///
  /// In en, this message translates to:
  /// **'Play missed days of the month to fill it with stars and win the gold cup!'**
  String get challengeHint;

  /// Button of the win card after a daily challenge: back to the calendar
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get challengeBack;

  /// Title of the screen listing the cups won each month
  ///
  /// In en, this message translates to:
  /// **'Cup collection'**
  String get cupsTitle;

  /// Gold cup (a star every day of a month)
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get cupGold;

  /// Silver cup (20 stars in a month)
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get cupSilver;

  /// Bronze cup (10 stars in a month)
  ///
  /// In en, this message translates to:
  /// **'Bronze'**
  String get cupBronze;

  /// Tag on this month's card in the cup collection
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get cupsPlaying;

  /// Tag on a month's card with a star every day
  ///
  /// In en, this message translates to:
  /// **'A star every day!'**
  String get cupsFull;

  /// Tag over the card that introduces a new kind of bus or obstacle the first time it shows up
  ///
  /// In en, this message translates to:
  /// **'New mechanic'**
  String get mechanicNew;

  /// Name of the gray bus that hides its color behind a ? until its way out is clear
  ///
  /// In en, this message translates to:
  /// **'Mystery bus'**
  String get hiddenBusTitle;

  /// No description provided for @hiddenBusHelp.
  ///
  /// In en, this message translates to:
  /// **'A gray bus with a ? hides its color.'**
  String get hiddenBusHelp;

  /// No description provided for @hiddenBusHint.
  ///
  /// In en, this message translates to:
  /// **'Clear the way in front of it and it shows its color. Then tap it like any other bus.'**
  String get hiddenBusHint;

  /// Name of the bus wrapped in a chain with a padlock: it cannot move until the passenger holding its key gets on a bus
  ///
  /// In en, this message translates to:
  /// **'Locked bus'**
  String get lockedBusTitle;

  /// No description provided for @lockedBusHelp.
  ///
  /// In en, this message translates to:
  /// **'A bus in chains won\'t move.'**
  String get lockedBusHelp;

  /// No description provided for @lockedBusHint.
  ///
  /// In en, this message translates to:
  /// **'One passenger holds its key over their head. When they get on a bus, the key opens the lock.'**
  String get lockedBusHint;

  /// Jam card text when bays are free but every bus that could leave is locked and nobody can board
  ///
  /// In en, this message translates to:
  /// **'Every bus that can drive out is locked, and nobody can get on to bring a key.\nUse the Crane to lift a locked bus, or play again.'**
  String get jamLockedBody;

  /// Name of the red and white barrier on a lot edge: buses cannot drive across it until the passenger holding its card gets on a bus
  ///
  /// In en, this message translates to:
  /// **'Barrier'**
  String get barrierTitle;

  /// No description provided for @barrierHelp.
  ///
  /// In en, this message translates to:
  /// **'A red and white barrier stops every bus behind it.'**
  String get barrierHelp;

  /// No description provided for @barrierHint.
  ///
  /// In en, this message translates to:
  /// **'One passenger holds a card over their head. When they get on a bus, the card opens the barrier of its color.'**
  String get barrierHint;

  /// Jam card text when bays are free but every bus that could leave is behind a barrier and nobody can board
  ///
  /// In en, this message translates to:
  /// **'Every bus that could drive out is stuck behind a barrier, and nobody can get on to bring a card.\nUse the Crane to lift a bus past it, or play again.'**
  String get jamBarredBody;

  /// No description provided for @skinCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get skinCity;

  /// No description provided for @skinRocket.
  ///
  /// In en, this message translates to:
  /// **'Rocket'**
  String get skinRocket;

  /// No description provided for @skinRaceCar.
  ///
  /// In en, this message translates to:
  /// **'Race car'**
  String get skinRaceCar;

  /// Button on the skin the buses are drawn with now.
  ///
  /// In en, this message translates to:
  /// **'In use'**
  String get shopSkinWorn;

  /// Button that switches the buses to a skin already bought.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get shopSkinWear;

  /// On the card of a skin the player has but does not use. Keep it short
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get shopSkinOwned;

  /// No description provided for @skinClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get skinClassic;

  /// No description provided for @skinAstronaut.
  ///
  /// In en, this message translates to:
  /// **'Astronaut'**
  String get skinAstronaut;

  /// Passenger skin: a racing driver in helmet and racing suit.
  ///
  /// In en, this message translates to:
  /// **'Racer'**
  String get skinRacer;

  /// Notice when the locked calendar button on the home screen is tapped
  ///
  /// In en, this message translates to:
  /// **'Daily challenge opens at level {level}'**
  String challengeLocked(int level);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'th',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
