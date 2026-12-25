// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get boosterCrane => 'Grúa';

  @override
  String get boosterRecolor => 'Cambiar colores';

  @override
  String get boosterCraneHelp =>
      'Elige cualquier autobús del aparcamiento y llévalo directo a la parada. Necesita una plaza libre.';

  @override
  String get boosterRecolorHelp =>
      'Intercambia los colores de los autobuses del aparcamiento (solo entre autobuses de la misma longitud).';

  @override
  String get boosterNeedFreeBay =>
      'Necesitas una plaza libre para usar la grúa.';

  @override
  String get boosterNeedTwoBuses =>
      'Necesitas al menos 2 autobuses en el aparcamiento.';

  @override
  String get notEnoughCoins => 'No tienes suficientes monedas.';

  @override
  String get adNotReady =>
      'El anuncio aún no está listo. Inténtalo en unos minutos.';

  @override
  String get pickBusToCrane =>
      'Toca un autobús del aparcamiento para levantarlo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get shopTitle => 'Tienda';

  @override
  String get shopTabDeals => 'Ofertas';

  @override
  String get shopTabBoosters => 'Potenciadores';

  @override
  String get shopTabBuses => 'Buses';

  @override
  String get shopTabPassengers => 'Pasajeros';

  @override
  String get shopNotAvailableHere =>
      'La tienda no está disponible en este dispositivo.';

  @override
  String get shopBoosterPack => 'Pack de potenciadores';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters de cada potenciador + $coins monedas';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail => 'Sin anuncios entre niveles + 1 plaza VIP';

  @override
  String get shopOwned => 'Comprado';

  @override
  String get shopActive => 'Activo';

  @override
  String get shopAdPrivacy => 'Privacidad de anuncios';

  @override
  String get shopThanks => '¡Gracias por tu apoyo!';

  @override
  String get shopPending => 'Pago pendiente. Lo recibirás cuando se complete.';

  @override
  String get shopFailed => 'La compra no se completó. Inténtalo más tarde.';

  @override
  String get shopNotReady => 'La tienda aún no está lista.';

  @override
  String get shopComingSoon => 'Próximamente';

  @override
  String get shopComingSoonNote =>
      'Algunos artículos aún no están a la venta. ¡Vuelve más tarde!';

  @override
  String get shopBack => 'Atrás';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Combo x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Oferta semanal';

  @override
  String get winTitle => '¡Has ganado!';

  @override
  String get winSubtitle => 'Todos los pasajeros van de camino.';

  @override
  String get winDoubleCoins => 'Doblar monedas';

  @override
  String get winNext => 'Siguiente nivel';

  @override
  String get jamTitle => '¡Atasco!';

  @override
  String get jamBody =>
      'La parada está llena y ningún autobús puede llevar a los pasajeros del bordillo.\nRevivir: la parada tiene 1 plaza más.';

  @override
  String jamStationMax(int bays) {
    return 'La parada ya tiene $bays plazas.';
  }

  @override
  String get jamRevive => 'Revivir';

  @override
  String get jamOrUseBooster => 'o usa un potenciador abajo';

  @override
  String get jamRestart => 'Jugar de nuevo';

  @override
  String get restartTitle => '¿Jugar este nivel de nuevo?';

  @override
  String get restartBody =>
      'El nivel empieza desde el principio. Los potenciadores y monedas gastados no se devuelven.';

  @override
  String unlockTitle(String name) {
    return 'Nuevo potenciador: $name';
  }

  @override
  String get unlockHoldHint =>
      'Mantén pulsado un potenciador para volver a leer esto.';

  @override
  String unlockGift(int count) {
    return 'Te regalamos $count usos.';
  }

  @override
  String get unlockPlay => 'Jugar';

  @override
  String get gameFull => '¡LLENO!';

  @override
  String gameCombo(int count) {
    return '¡COMBO x$count!';
  }

  @override
  String get gameRoadFull => '¡Calle llena!';

  @override
  String get gameStationFull => '¡Parada llena!';

  @override
  String homePlay(int level) {
    return 'Jugar · Nivel $level';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSound => 'Efectos de sonido';

  @override
  String get settingsSoundOff => 'Silenciar efectos';

  @override
  String get settingsSoundOn => 'Activar efectos';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsMusicOff => 'Silenciar música';

  @override
  String get settingsMusicOn => 'Activar música';

  @override
  String get settingsDone => 'Listo';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Idioma del teléfono';

  @override
  String get hudHome => 'Inicio';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Compra una vez, tuyo para siempre.';

  @override
  String get premiumBenefitsLink => '¿Qué incluye?';

  @override
  String get premiumBenefitVip => 'Plaza VIP: una plaza más en cada nivel';

  @override
  String get premiumBenefitNoAds => 'Sin anuncios entre niveles';

  @override
  String get premiumBenefitRewarded => 'Anuncios con premio solo si tú quieres';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Recibe $coins monedas al instante';
  }

  @override
  String get boosterHelpTitle => 'Potenciadores';

  @override
  String get boosterHelpOk => 'Entendido';

  @override
  String get dailyTitle => 'Premio diario';

  @override
  String get dailySubtitle =>
      'Un regalo cada día, el mejor el día 7. Si fallas un día, vuelves al día 1.';

  @override
  String dailyDay(int day) {
    return 'Día $day';
  }

  @override
  String get dailyClaim => 'Recoger';

  @override
  String get dailyDouble => 'Recoger x2';

  @override
  String get dailyComeBack => 'Vuelve mañana por el siguiente regalo.';

  @override
  String get updateReadyTitle => '¡Nueva versión!';

  @override
  String get updateReadyBody => 'La nueva versión ya se descargó.';

  @override
  String get updateReadyNote =>
      'Reinicia el juego para instalarla. Tu progreso se conserva.';

  @override
  String get updateRestart => 'Reiniciar';

  @override
  String get updateLater => 'Más tarde';

  @override
  String get settingsBusEffects => 'Efectos de los buses';

  @override
  String get settingsScenery => 'Paisaje';

  @override
  String get sceneryAuto => 'Auto';

  @override
  String get sceneryTime => 'Hora del día';

  @override
  String get sceneryWeather => 'Clima';

  @override
  String get sceneryDay => 'Día';

  @override
  String get sceneryDusk => 'Atardecer';

  @override
  String get sceneryNight => 'Noche';

  @override
  String get sceneryClear => 'Despejado';

  @override
  String get scenerySnow => 'Nieve';

  @override
  String get sceneryAutoHint =>
      'Auto sigue la hora del móvil; el clima cambia cada pocas horas.';

  @override
  String get challengeTitle => 'Reto diario';

  @override
  String challengeHud(String date) {
    return 'Reto $date';
  }

  @override
  String challengePlay(int day) {
    return 'Jugar · Día $day';
  }

  @override
  String get challengeDone => 'Reto completado';

  @override
  String get challengeToday => 'Hoy';

  @override
  String get challengeLegendDone => 'Hecho';

  @override
  String get challengeLegendMissed => 'Perdido, juégalo luego';

  @override
  String get challengeLegendLocked => 'Aún no';

  @override
  String get challengeHint =>
      '¡Juega los días perdidos del mes para llenarlo de estrellas y ganar la copa de oro!';

  @override
  String get challengeBack => 'Calendario';

  @override
  String get cupsTitle => 'Colección de copas';

  @override
  String get cupGold => 'Oro';

  @override
  String get cupSilver => 'Plata';

  @override
  String get cupBronze => 'Bronce';

  @override
  String get cupsPlaying => 'En curso';

  @override
  String get cupsFull => '¡Una estrella cada día!';

  @override
  String get mechanicNew => 'Nueva mecánica';

  @override
  String get hiddenBusTitle => 'Autobús misterioso';

  @override
  String get hiddenBusHelp => 'Un autobús gris con ? oculta su color.';

  @override
  String get hiddenBusHint =>
      'Despeja el camino delante de él y mostrará su color. Luego tócalo como cualquier otro autobús.';

  @override
  String get lockedBusTitle => 'Autobús con candado';

  @override
  String get lockedBusHelp => 'Un autobús encadenado no se mueve.';

  @override
  String get lockedBusHint =>
      'Un pasajero lleva su llave sobre la cabeza. Cuando sube a un autobús, la llave abre el candado.';

  @override
  String get jamLockedBody =>
      'Todos los autobuses que pueden salir tienen candado y nadie puede subir para traer una llave.\nUsa la Grúa para levantar un autobús con candado o juega de nuevo.';

  @override
  String get barrierTitle => 'Barrera';

  @override
  String get barrierHelp =>
      'Una barrera roja y blanca detiene a todos los autobuses detrás de ella.';

  @override
  String get barrierHint =>
      'Un pasajero lleva una tarjeta sobre la cabeza. Cuando sube a un autobús, la tarjeta abre la barrera de su color.';

  @override
  String get jamBarredBody =>
      'Todos los autobuses que pueden salir están detrás de una barrera y nadie puede subir para traer una tarjeta.\nUsa la Grúa para pasar un autobús por encima o juega de nuevo.';

  @override
  String get skinCity => 'Ciudad';

  @override
  String get skinRocket => 'Cohete';

  @override
  String get skinRaceCar => 'Coche de carreras';

  @override
  String get shopSkinWorn => 'En uso';

  @override
  String get shopSkinWear => 'Usar';

  @override
  String get shopSkinOwned => 'Tuyo';

  @override
  String get skinClassic => 'Clásico';

  @override
  String get skinAstronaut => 'Astronauta';

  @override
  String get skinRacer => 'Piloto';

  @override
  String challengeLocked(int level) {
    return 'El reto diario se abre en el nivel $level';
  }
}
