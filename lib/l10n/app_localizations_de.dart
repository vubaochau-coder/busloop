// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Level $level';
  }

  @override
  String get boosterCrane => 'Kran';

  @override
  String get boosterRecolor => 'Farben tauschen';

  @override
  String get boosterCraneHelp =>
      'Wähle einen beliebigen Bus auf dem Parkplatz und hebe ihn direkt zur Haltestelle. Braucht einen freien Stellplatz.';

  @override
  String get boosterRecolorHelp =>
      'Tauscht die Farben der Busse auf dem Parkplatz (nur zwischen gleich langen Bussen).';

  @override
  String get boosterNeedFreeBay =>
      'Für den Kran brauchst du einen freien Stellplatz.';

  @override
  String get boosterNeedTwoBuses =>
      'Es müssen mindestens 2 Busse auf dem Parkplatz stehen.';

  @override
  String get notEnoughCoins => 'Nicht genug Münzen.';

  @override
  String get adNotReady =>
      'Die Werbung ist noch nicht bereit. Versuch es in ein paar Minuten.';

  @override
  String get pickBusToCrane =>
      'Tippe auf einen Bus auf dem Parkplatz, um ihn anzuheben';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopTabDeals => 'Angebote';

  @override
  String get shopTabBoosters => 'Booster';

  @override
  String get shopTabBuses => 'Busse';

  @override
  String get shopTabPassengers => 'Fahrgäste';

  @override
  String get shopNotAvailableHere =>
      'Der Shop ist auf diesem Gerät nicht verfügbar.';

  @override
  String get shopBoosterPack => 'Booster-Paket';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters von jedem Booster + $coins Münzen';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail =>
      'Keine Werbung zwischen den Levels + 1 VIP-Stellplatz';

  @override
  String get shopOwned => 'Gekauft';

  @override
  String get shopActive => 'Aktiv';

  @override
  String get shopAdPrivacy => 'Werbe-Datenschutz';

  @override
  String get shopThanks => 'Danke für deine Unterstützung!';

  @override
  String get shopPending =>
      'Zahlung ausstehend. Du bekommst es, sobald sie abgeschlossen ist.';

  @override
  String get shopFailed =>
      'Der Kauf hat nicht geklappt. Versuch es später erneut.';

  @override
  String get shopNotReady => 'Der Shop ist noch nicht bereit.';

  @override
  String get shopComingSoon => 'Bald da';

  @override
  String get shopComingSoonNote =>
      'Einige Artikel gibt es noch nicht. Schau später wieder vorbei!';

  @override
  String get shopBack => 'Zurück';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Kombi x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Wochenangebot';

  @override
  String get winTitle => 'Gewonnen!';

  @override
  String get winSubtitle => 'Alle Fahrgäste sind unterwegs.';

  @override
  String get winDoubleCoins => 'Münzen verdoppeln';

  @override
  String get winNext => 'Nächstes Level';

  @override
  String get jamTitle => 'Stau!';

  @override
  String get jamBody =>
      'Die Haltestelle ist voll und kein Bus dort kann die Fahrgäste am Bordstein mitnehmen.\nWiederbeleben: Die Haltestelle bekommt 1 Stellplatz mehr.';

  @override
  String jamStationMax(int bays) {
    return 'Die Haltestelle hat schon $bays Stellplätze.';
  }

  @override
  String get jamRevive => 'Wiederbeleben';

  @override
  String get jamOrUseBooster => 'oder nutze unten einen Booster';

  @override
  String get jamRestart => 'Nochmal spielen';

  @override
  String get restartTitle => 'Level nochmal spielen?';

  @override
  String get restartBody =>
      'Das Level beginnt von vorn. Benutzte Booster und Münzen gibt es nicht zurück.';

  @override
  String unlockTitle(String name) {
    return 'Neuer Booster: $name';
  }

  @override
  String get unlockHoldHint =>
      'Halte eine Booster-Taste gedrückt, um das erneut zu lesen.';

  @override
  String unlockGift(int count) {
    return 'Geschenk: $count Gratis-Einsätze.';
  }

  @override
  String get unlockPlay => 'Spielen';

  @override
  String get gameFull => 'VOLL!';

  @override
  String gameCombo(int count) {
    return 'KOMBO x$count!';
  }

  @override
  String get gameRoadFull => 'Straße voll!';

  @override
  String get gameStationFull => 'Haltestelle voll!';

  @override
  String homePlay(int level) {
    return 'Spielen · Level $level';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsSound => 'Soundeffekte';

  @override
  String get settingsSoundOff => 'Soundeffekte aus';

  @override
  String get settingsSoundOn => 'Soundeffekte an';

  @override
  String get settingsMusic => 'Musik';

  @override
  String get settingsMusicOff => 'Musik aus';

  @override
  String get settingsMusicOn => 'Musik an';

  @override
  String get settingsDone => 'Fertig';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get languageSystem => 'Sprache des Handys';

  @override
  String get hudHome => 'Start';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Einmal kaufen, für immer behalten.';

  @override
  String get premiumBenefitsLink => 'Was ist enthalten?';

  @override
  String get premiumBenefitVip =>
      'VIP-Stellplatz: ein Stellplatz mehr in jedem Level';

  @override
  String get premiumBenefitNoAds => 'Keine Werbung zwischen den Levels';

  @override
  String get premiumBenefitRewarded => 'Bonus-Werbung nur, wenn du willst';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Sofort $coins Münzen dazu';
  }

  @override
  String get boosterHelpTitle => 'Booster';

  @override
  String get boosterHelpOk => 'Verstanden';

  @override
  String get dailyTitle => 'Tagesbonus';

  @override
  String get dailySubtitle =>
      'Jeden Tag ein Geschenk, das beste an Tag 7. Einen Tag verpasst: zurück zu Tag 1.';

  @override
  String dailyDay(int day) {
    return 'Tag $day';
  }

  @override
  String get dailyClaim => 'Abholen';

  @override
  String get dailyDouble => 'Abholen x2';

  @override
  String get dailyComeBack => 'Komm morgen wieder für das nächste Geschenk.';

  @override
  String get updateReadyTitle => 'Neue Version!';

  @override
  String get updateReadyBody => 'Die neue Version ist heruntergeladen.';

  @override
  String get updateReadyNote =>
      'Starte das Spiel neu, um sie zu installieren. Dein Fortschritt bleibt erhalten.';

  @override
  String get updateRestart => 'Neu starten';

  @override
  String get updateLater => 'Später';

  @override
  String get settingsBusEffects => 'Bus-Effekte';

  @override
  String get settingsScenery => 'Kulisse';

  @override
  String get sceneryAuto => 'Auto';

  @override
  String get sceneryTime => 'Tageszeit';

  @override
  String get sceneryWeather => 'Wetter';

  @override
  String get sceneryDay => 'Tag';

  @override
  String get sceneryDusk => 'Dämmerung';

  @override
  String get sceneryNight => 'Nacht';

  @override
  String get sceneryClear => 'Klar';

  @override
  String get scenerySnow => 'Schnee';

  @override
  String get sceneryAutoHint =>
      'Auto folgt der Uhr deines Handys; das Wetter wechselt alle paar Stunden.';

  @override
  String get challengeTitle => 'Tägliche Herausforderung';

  @override
  String challengeHud(String date) {
    return 'Herausforderung $date';
  }

  @override
  String challengePlay(int day) {
    return 'Spielen · Tag $day';
  }

  @override
  String get challengeDone => 'Herausforderung geschafft';

  @override
  String get challengeToday => 'Heute';

  @override
  String get challengeLegendDone => 'Geschafft';

  @override
  String get challengeLegendMissed => 'Verpasst, nachholbar';

  @override
  String get challengeLegendLocked => 'Noch nicht';

  @override
  String get challengeHint =>
      'Hol verpasste Tage des Monats nach, sammle alle Sterne und gewinne den goldenen Pokal!';

  @override
  String get challengeBack => 'Kalender';

  @override
  String get cupsTitle => 'Pokalsammlung';

  @override
  String get cupGold => 'Gold';

  @override
  String get cupSilver => 'Silber';

  @override
  String get cupBronze => 'Bronze';

  @override
  String get cupsPlaying => 'Läuft';

  @override
  String get cupsFull => 'Jeden Tag ein Stern!';

  @override
  String get mechanicNew => 'Neue Spielmechanik';

  @override
  String get hiddenBusTitle => 'Rätselbus';

  @override
  String get hiddenBusHelp => 'Ein grauer Bus mit ? verbirgt seine Farbe.';

  @override
  String get hiddenBusHint =>
      'Mach den Weg vor ihm frei, dann zeigt er seine Farbe. Tippe ihn dann wie jeden anderen Bus an.';

  @override
  String get lockedBusTitle => 'Verschlossener Bus';

  @override
  String get lockedBusHelp => 'Ein Bus in Ketten fährt nicht los.';

  @override
  String get lockedBusHint =>
      'Ein Fahrgast hält den Schlüssel über dem Kopf. Steigt er in einen Bus, öffnet der Schlüssel das Schloss.';

  @override
  String get jamLockedBody =>
      'Jeder Bus, der losfahren könnte, ist verschlossen, und niemand kann einsteigen, um einen Schlüssel zu bringen.\nHeb mit dem Kran einen verschlossenen Bus heraus oder spiel nochmal.';

  @override
  String get barrierTitle => 'Schranke';

  @override
  String get barrierHelp =>
      'Eine rot-weiße Schranke hält jeden Bus dahinter auf.';

  @override
  String get barrierHint =>
      'Ein Fahrgast hält eine Karte über dem Kopf. Steigt er in einen Bus, öffnet die Karte die Schranke in ihrer Farbe.';

  @override
  String get jamBarredBody =>
      'Jeder Bus, der losfahren könnte, steht hinter einer Schranke, und niemand kann einsteigen, um eine Karte zu bringen.\nHeb mit dem Kran einen Bus darüber oder spiel nochmal.';

  @override
  String get skinCity => 'Stadt';

  @override
  String get skinRocket => 'Rakete';

  @override
  String get skinRaceCar => 'Rennwagen';

  @override
  String get shopSkinWorn => 'Aktiv';

  @override
  String get shopSkinWear => 'Nutzen';

  @override
  String get shopSkinOwned => 'Vorhanden';

  @override
  String get skinClassic => 'Klassisch';

  @override
  String get skinAstronaut => 'Astronaut';

  @override
  String get skinRacer => 'Rennfahrer';

  @override
  String challengeLocked(int level) {
    return 'Die tägliche Herausforderung öffnet ab Level $level';
  }
}
