// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Pixel Bus Loop';

  @override
  String hudLevel(int level) {
    return 'Livello $level';
  }

  @override
  String hudPassengersLeft(int left, int total) {
    return 'Passeggeri: $left / $total';
  }

  @override
  String get hudSoundOff => 'Disattiva audio';

  @override
  String get hudSoundOn => 'Attiva audio';

  @override
  String get hudRestart => 'Ricomincia';

  @override
  String get boosterCrane => 'Gru';

  @override
  String get boosterExtraBay => '+1 posto';

  @override
  String get boosterRecolor => 'Cambia colori';

  @override
  String get boosterCraneHelp =>
      'Scegli un autobus qualsiasi nel parcheggio e sollevalo fino alla fermata. Serve un posto libero.';

  @override
  String get boosterExtraBayHelp =>
      'La fermata ha 1 posto in più fino alla fine del livello. Una volta per livello.';

  @override
  String get boosterRecolorHelp =>
      'Scambia i colori degli autobus nel parcheggio (solo tra autobus della stessa lunghezza).';

  @override
  String get boosterNeedFreeBay => 'Serve un posto libero per usare la gru.';

  @override
  String get boosterExtraBayUsed =>
      '+1 posto si può usare solo una volta per livello.';

  @override
  String get boosterStationMax => 'La fermata ha già tutti i posti.';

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
  String get shopNotAvailableHere =>
      'Il negozio non è disponibile su questo dispositivo.';

  @override
  String get shopBoosterPack => 'Pacchetto potenziamenti';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters di ogni potenziamento + $coins monete';
  }

  @override
  String get shopRemoveAds => 'Rimuovi annunci';

  @override
  String get shopRemoveAdsDetail => 'Niente più annunci tra i livelli';

  @override
  String get shopOwned => 'Acquistato';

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
  String unlockTitle(String name) {
    return 'Nuovo potenziamento: $name';
  }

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
  String get gameStationFull => 'Fermata piena!';

  @override
  String homePlay(int level) {
    return 'Gioca · Livello $level';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsSound => 'Suono';

  @override
  String get settingsHaptics => 'Vibrazione';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get languageSystem => 'Lingua del telefono';

  @override
  String get hudHome => 'Home';
}
