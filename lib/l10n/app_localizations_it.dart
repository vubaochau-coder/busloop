// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Livello $level';
  }

  @override
  String get boosterCrane => 'Gru';

  @override
  String get boosterRecolor => 'Cambia colori';

  @override
  String get boosterCraneHelp =>
      'Scegli un autobus qualsiasi nel parcheggio e sollevalo fino alla fermata. Serve un posto libero.';

  @override
  String get boosterRecolorHelp =>
      'Scambia i colori degli autobus nel parcheggio (solo tra autobus della stessa lunghezza).';

  @override
  String get boosterNeedFreeBay => 'Serve un posto libero per usare la gru.';

  @override
  String get boosterNeedTwoBuses => 'Servono almeno 2 autobus nel parcheggio.';

  @override
  String get notEnoughCoins => 'Monete insufficienti.';

  @override
  String get adNotReady =>
      'L\'annuncio non è ancora pronto. Riprova tra qualche minuto.';

  @override
  String get pickBusToCrane => 'Tocca un autobus nel parcheggio per sollevarlo';

  @override
  String get cancel => 'Annulla';

  @override
  String get shopTitle => 'Negozio';

  @override
  String get shopTabDeals => 'Offerte';

  @override
  String get shopTabBoosters => 'Potenziamenti';

  @override
  String get shopTabBuses => 'Bus';

  @override
  String get shopTabPassengers => 'Passeggeri';

  @override
  String get shopNotAvailableHere =>
      'Il negozio non è disponibile su questo dispositivo.';

  @override
  String get shopBoosterPack => 'Pacchetto potenziamenti';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters di ogni potenziamento + $coins monete';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail =>
      'Niente pubblicità tra i livelli + 1 posto VIP';

  @override
  String get shopOwned => 'Acquistato';

  @override
  String get shopActive => 'Attivo';

  @override
  String get shopAdPrivacy => 'Privacy annunci';

  @override
  String get shopThanks => 'Grazie per il tuo supporto!';

  @override
  String get shopPending =>
      'Pagamento in sospeso. Lo riceverai appena completato.';

  @override
  String get shopFailed =>
      'L\'acquisto non è andato a buon fine. Riprova più tardi.';

  @override
  String get shopNotReady => 'Il negozio non è ancora pronto.';

  @override
  String get shopComingSoon => 'In arrivo';

  @override
  String get shopComingSoonNote =>
      'Alcuni articoli non sono ancora in vendita. Torna più tardi!';

  @override
  String get shopBack => 'Indietro';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Combo x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Offerta settimanale';

  @override
  String get winTitle => 'Hai vinto!';

  @override
  String get winSubtitle => 'Tutti i passeggeri sono in viaggio.';

  @override
  String get winDoubleCoins => 'Raddoppia monete';

  @override
  String get winNext => 'Livello successivo';

  @override
  String get jamTitle => 'Ingorgo!';

  @override
  String get jamBody =>
      'La fermata è piena e nessun autobus può prendere i passeggeri sul marciapiede.\nRianima: la fermata ha 1 posto in più.';

  @override
  String jamStationMax(int bays) {
    return 'La fermata ha già $bays posti.';
  }

  @override
  String get jamRevive => 'Rianima';

  @override
  String get jamOrUseBooster => 'oppure usa un potenziamento qui sotto';

  @override
  String get jamRestart => 'Gioca ancora';

  @override
  String get restartTitle => 'Giocare ancora questo livello?';

  @override
  String get restartBody =>
      'Il livello ricomincia da capo. Potenziamenti e monete spesi non vengono restituiti.';

  @override
  String unlockTitle(String name) {
    return 'Nuovo potenziamento: $name';
  }

  @override
  String get unlockHoldHint =>
      'Tieni premuto un potenziamento per rileggere questo.';

  @override
  String unlockGift(int count) {
    return 'In regalo $count utilizzi.';
  }

  @override
  String get unlockPlay => 'Gioca';

  @override
  String get gameFull => 'PIENO!';

  @override
  String gameCombo(int count) {
    return 'COMBO x$count!';
  }

  @override
  String get gameRoadFull => 'Strada piena!';

  @override
  String get gameStationFull => 'Fermata piena!';

  @override
  String homePlay(int level) {
    return 'Gioca · Livello $level';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSound => 'Effetti sonori';

  @override
  String get settingsSoundOff => 'Disattiva effetti';

  @override
  String get settingsSoundOn => 'Attiva effetti';

  @override
  String get settingsMusic => 'Musica';

  @override
  String get settingsMusicOff => 'Disattiva musica';

  @override
  String get settingsMusicOn => 'Attiva musica';

  @override
  String get settingsDone => 'Fatto';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get languageSystem => 'Lingua del telefono';

  @override
  String get hudHome => 'Home';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Compra una volta, tuo per sempre.';

  @override
  String get premiumBenefitsLink => 'Cosa include?';

  @override
  String get premiumBenefitVip => 'Posto VIP: un posto in più in ogni livello';

  @override
  String get premiumBenefitNoAds => 'Niente pubblicità tra i livelli';

  @override
  String get premiumBenefitRewarded => 'Pubblicità bonus solo se vuoi tu';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Ricevi subito $coins monete';
  }

  @override
  String get boosterHelpTitle => 'Potenziamenti';

  @override
  String get boosterHelpOk => 'Ho capito';

  @override
  String get dailyTitle => 'Premio giornaliero';

  @override
  String get dailySubtitle =>
      'Un regalo ogni giorno, il migliore al giorno 7. Salti un giorno e si riparte dal giorno 1.';

  @override
  String dailyDay(int day) {
    return 'Giorno $day';
  }

  @override
  String get dailyClaim => 'Ritira';

  @override
  String get dailyDouble => 'Ritira x2';

  @override
  String get dailyComeBack => 'Torna domani per il prossimo regalo.';

  @override
  String get updateReadyTitle => 'Nuova versione!';

  @override
  String get updateReadyBody => 'La nuova versione è stata scaricata.';

  @override
  String get updateReadyNote =>
      'Riavvia il gioco per installarla. I tuoi progressi restano salvati.';

  @override
  String get updateRestart => 'Riavvia';

  @override
  String get updateLater => 'Più tardi';

  @override
  String get settingsBusEffects => 'Effetti degli autobus';

  @override
  String get settingsScenery => 'Scenario';

  @override
  String get sceneryAuto => 'Auto';

  @override
  String get sceneryTime => 'Ora del giorno';

  @override
  String get sceneryWeather => 'Meteo';

  @override
  String get sceneryDay => 'Giorno';

  @override
  String get sceneryDusk => 'Tramonto';

  @override
  String get sceneryNight => 'Notte';

  @override
  String get sceneryClear => 'Sereno';

  @override
  String get scenerySnow => 'Neve';

  @override
  String get sceneryAutoHint =>
      'Auto segue l\'ora del telefono; il meteo cambia ogni poche ore.';

  @override
  String get challengeTitle => 'Sfida del giorno';

  @override
  String challengeHud(String date) {
    return 'Sfida $date';
  }

  @override
  String challengePlay(int day) {
    return 'Gioca · Giorno $day';
  }

  @override
  String get challengeDone => 'Sfida completata';

  @override
  String get challengeToday => 'Oggi';

  @override
  String get challengeLegendDone => 'Fatto';

  @override
  String get challengeLegendMissed => 'Perso, recuperabile';

  @override
  String get challengeLegendLocked => 'Non ancora';

  @override
  String get challengeHint =>
      'Recupera i giorni persi del mese per riempirlo di stelle e vincere la coppa d\'oro!';

  @override
  String get challengeBack => 'Calendario';

  @override
  String get cupsTitle => 'Collezione di coppe';

  @override
  String get cupGold => 'Oro';

  @override
  String get cupSilver => 'Argento';

  @override
  String get cupBronze => 'Bronzo';

  @override
  String get cupsPlaying => 'In corso';

  @override
  String get cupsFull => 'Una stella ogni giorno!';

  @override
  String get mechanicNew => 'Nuova meccanica';

  @override
  String get hiddenBusTitle => 'Autobus misterioso';

  @override
  String get hiddenBusHelp => 'Un autobus grigio con ? nasconde il suo colore.';

  @override
  String get hiddenBusHint =>
      'Libera la strada davanti a lui e mostrerà il colore. Poi toccalo come ogni altro autobus.';

  @override
  String get lockedBusTitle => 'Autobus lucchettato';

  @override
  String get lockedBusHelp => 'Un autobus in catene non si muove.';

  @override
  String get lockedBusHint =>
      'Un passeggero tiene la chiave sopra la testa. Quando sale su un autobus, la chiave apre il lucchetto.';

  @override
  String get jamLockedBody =>
      'Tutti gli autobus che possono uscire sono chiusi e nessuno può salire per portare una chiave.\nUsa la Gru per sollevare un autobus chiuso o gioca ancora.';

  @override
  String get barrierTitle => 'Sbarra';

  @override
  String get barrierHelp =>
      'Una sbarra bianca e rossa ferma ogni autobus dietro di sé.';

  @override
  String get barrierHint =>
      'Un passeggero tiene una tessera sopra la testa. Quando sale su un autobus, la tessera apre la sbarra del suo colore.';

  @override
  String get jamBarredBody =>
      'Tutti gli autobus che possono uscire sono fermi dietro una sbarra e nessuno può salire per portare una tessera.\nUsa la Gru per sollevare un autobus oltre la sbarra o gioca ancora.';

  @override
  String get skinCity => 'Città';

  @override
  String get skinRocket => 'Razzo';

  @override
  String get skinRaceCar => 'Auto da corsa';

  @override
  String get shopSkinWorn => 'In uso';

  @override
  String get shopSkinWear => 'Usa';

  @override
  String get shopSkinOwned => 'Ottenuta';

  @override
  String get skinClassic => 'Classico';

  @override
  String get skinAstronaut => 'Astronauta';

  @override
  String get skinRacer => 'Pilota';

  @override
  String challengeLocked(int level) {
    return 'La sfida del giorno si apre al livello $level';
  }
}
