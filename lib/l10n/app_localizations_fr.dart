// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String get boosterCrane => 'Grue';

  @override
  String get boosterRecolor => 'Changer les couleurs';

  @override
  String get boosterCraneHelp =>
      'Choisissez n\'importe quel bus du parking et soulevez-le jusqu\'à l\'arrêt. Il faut une place libre.';

  @override
  String get boosterRecolorHelp =>
      'Échange les couleurs des bus du parking (seulement entre bus de même longueur).';

  @override
  String get boosterNeedFreeBay =>
      'Il faut une place libre pour utiliser la grue.';

  @override
  String get boosterNeedTwoBuses => 'Il faut au moins 2 bus dans le parking.';

  @override
  String get notEnoughCoins => 'Pas assez de pièces.';

  @override
  String get adNotReady =>
      'La pub n\'est pas encore prête. Réessayez dans quelques minutes.';

  @override
  String get pickBusToCrane => 'Touchez un bus du parking pour le soulever';

  @override
  String get cancel => 'Annuler';

  @override
  String get shopTitle => 'Boutique';

  @override
  String get shopTabDeals => 'Offres';

  @override
  String get shopTabBoosters => 'Bonus';

  @override
  String get shopTabBuses => 'Bus';

  @override
  String get shopTabPassengers => 'Passagers';

  @override
  String get shopNotAvailableHere =>
      'La boutique n\'est pas disponible sur cet appareil.';

  @override
  String get shopBoosterPack => 'Pack de bonus';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters de chaque bonus + $coins pièces';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail =>
      'Plus de pubs entre les niveaux + 1 place VIP';

  @override
  String get shopOwned => 'Acheté';

  @override
  String get shopActive => 'Activé';

  @override
  String get shopAdPrivacy => 'Confidentialité des pubs';

  @override
  String get shopThanks => 'Merci pour votre soutien !';

  @override
  String get shopPending =>
      'Paiement en attente. Vous le recevrez une fois terminé.';

  @override
  String get shopFailed => 'L\'achat n\'a pas abouti. Réessayez plus tard.';

  @override
  String get shopNotReady => 'La boutique n\'est pas encore prête.';

  @override
  String get shopComingSoon => 'Bientôt';

  @override
  String get shopComingSoonNote =>
      'Certains articles ne sont pas encore en vente. Revenez plus tard !';

  @override
  String get shopBack => 'Retour';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Lot x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Offre de la semaine';

  @override
  String get winTitle => 'Gagné !';

  @override
  String get winSubtitle => 'Tous les passagers sont en route.';

  @override
  String get winDoubleCoins => 'Doubler les pièces';

  @override
  String get winNext => 'Niveau suivant';

  @override
  String get jamTitle => 'Embouteillage !';

  @override
  String get jamBody =>
      'L\'arrêt est plein et aucun bus ne peut prendre les passagers au bord du trottoir.\nRevivre : l\'arrêt a 1 place de plus.';

  @override
  String jamStationMax(int bays) {
    return 'L\'arrêt a déjà $bays places.';
  }

  @override
  String get jamRevive => 'Revivre';

  @override
  String get jamOrUseBooster => 'ou utilisez un bonus ci-dessous';

  @override
  String get jamRestart => 'Rejouer';

  @override
  String get restartTitle => 'Rejouer ce niveau ?';

  @override
  String get restartBody =>
      'Le niveau reprend au début. Les bonus et pièces dépensés ne sont pas rendus.';

  @override
  String unlockTitle(String name) {
    return 'Nouveau bonus : $name';
  }

  @override
  String get unlockHoldHint =>
      'Appuyez longuement sur un bonus pour relire ceci.';

  @override
  String unlockGift(int count) {
    return '$count utilisations offertes.';
  }

  @override
  String get unlockPlay => 'Jouer';

  @override
  String get gameFull => 'PLEIN !';

  @override
  String gameCombo(int count) {
    return 'COMBO x$count !';
  }

  @override
  String get gameRoadFull => 'Route pleine !';

  @override
  String get gameStationFull => 'Arrêt plein !';

  @override
  String homePlay(int level) {
    return 'Jouer · Niveau $level';
  }

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsSound => 'Effets sonores';

  @override
  String get settingsSoundOff => 'Couper les effets';

  @override
  String get settingsSoundOn => 'Activer les effets';

  @override
  String get settingsMusic => 'Musique';

  @override
  String get settingsMusicOff => 'Couper la musique';

  @override
  String get settingsMusicOn => 'Activer la musique';

  @override
  String get settingsDone => 'OK';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get languageSystem => 'Langue du téléphone';

  @override
  String get hudHome => 'Accueil';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Achat unique, pour toujours.';

  @override
  String get premiumBenefitsLink => 'Que contient-il ?';

  @override
  String get premiumBenefitVip =>
      'Place VIP : une place de plus à chaque niveau';

  @override
  String get premiumBenefitNoAds => 'Plus de pubs entre les niveaux';

  @override
  String get premiumBenefitRewarded => 'Pubs bonus seulement si tu le veux';

  @override
  String premiumBenefitCoins(int coins) {
    return '$coins pièces offertes tout de suite';
  }

  @override
  String get boosterHelpTitle => 'Bonus';

  @override
  String get boosterHelpOk => 'Compris';

  @override
  String get dailyTitle => 'Cadeau du jour';

  @override
  String get dailySubtitle =>
      'Un cadeau chaque jour, le meilleur au jour 7. Un jour manqué : retour au jour 1.';

  @override
  String dailyDay(int day) {
    return 'Jour $day';
  }

  @override
  String get dailyClaim => 'Prendre';

  @override
  String get dailyDouble => 'Prendre x2';

  @override
  String get dailyComeBack => 'Reviens demain pour le prochain cadeau.';

  @override
  String get updateReadyTitle => 'Nouvelle version !';

  @override
  String get updateReadyBody => 'La nouvelle version est téléchargée.';

  @override
  String get updateReadyNote =>
      'Redémarrez le jeu pour l\'installer. Votre progression est conservée.';

  @override
  String get updateRestart => 'Redémarrer';

  @override
  String get updateLater => 'Plus tard';

  @override
  String get settingsBusEffects => 'Effets des bus';

  @override
  String get settingsScenery => 'Décor';

  @override
  String get sceneryAuto => 'Auto';

  @override
  String get sceneryTime => 'Moment';

  @override
  String get sceneryWeather => 'Météo';

  @override
  String get sceneryDay => 'Jour';

  @override
  String get sceneryDusk => 'Crépuscule';

  @override
  String get sceneryNight => 'Nuit';

  @override
  String get sceneryClear => 'Dégagé';

  @override
  String get scenerySnow => 'Neige';

  @override
  String get sceneryAutoHint =>
      'Auto suit l\'heure du téléphone ; la météo change toutes les quelques heures.';

  @override
  String get challengeTitle => 'Défi du jour';

  @override
  String challengeHud(String date) {
    return 'Défi $date';
  }

  @override
  String challengePlay(int day) {
    return 'Jouer · Jour $day';
  }

  @override
  String get challengeDone => 'Défi terminé';

  @override
  String get challengeToday => 'Aujourd\'hui';

  @override
  String get challengeLegendDone => 'Fait';

  @override
  String get challengeLegendMissed => 'Manqué, à rattraper';

  @override
  String get challengeLegendLocked => 'Pas encore';

  @override
  String get challengeHint =>
      'Rattrapez les jours manqués du mois pour le remplir d\'étoiles et gagner la coupe d\'or !';

  @override
  String get challengeBack => 'Calendrier';

  @override
  String get cupsTitle => 'Collection de coupes';

  @override
  String get cupGold => 'Or';

  @override
  String get cupSilver => 'Argent';

  @override
  String get cupBronze => 'Bronze';

  @override
  String get cupsPlaying => 'En cours';

  @override
  String get cupsFull => 'Une étoile chaque jour !';

  @override
  String get mechanicNew => 'Nouvelle mécanique';

  @override
  String get hiddenBusTitle => 'Bus mystère';

  @override
  String get hiddenBusHelp => 'Un bus gris avec un ? cache sa couleur.';

  @override
  String get hiddenBusHint =>
      'Libérez la voie devant lui et il montre sa couleur. Touchez-le ensuite comme un autre bus.';

  @override
  String get lockedBusTitle => 'Bus cadenassé';

  @override
  String get lockedBusHelp => 'Un bus enchaîné ne bouge pas.';

  @override
  String get lockedBusHint =>
      'Un passager tient sa clé au-dessus de sa tête. Quand il monte dans un bus, la clé ouvre le cadenas.';

  @override
  String get jamLockedBody =>
      'Tous les bus qui peuvent sortir sont cadenassés et personne ne peut monter pour apporter une clé.\nUtilisez la Grue pour soulever un bus cadenassé, ou rejouez.';

  @override
  String get barrierTitle => 'Barrière';

  @override
  String get barrierHelp =>
      'Une barrière rouge et blanche arrête tous les bus derrière elle.';

  @override
  String get barrierHint =>
      'Un passager tient une carte au-dessus de sa tête. Quand il monte dans un bus, la carte ouvre la barrière de sa couleur.';

  @override
  String get jamBarredBody =>
      'Tous les bus qui peuvent sortir sont bloqués par une barrière et personne ne peut monter pour apporter une carte.\nUtilisez la Grue pour faire passer un bus, ou rejouez.';

  @override
  String get skinCity => 'Ville';

  @override
  String get skinRocket => 'Fusée';

  @override
  String get skinRaceCar => 'Voiture de course';

  @override
  String get shopSkinWorn => 'Utilisé';

  @override
  String get shopSkinWear => 'Utiliser';

  @override
  String get shopSkinOwned => 'Obtenu';

  @override
  String get skinClassic => 'Classique';

  @override
  String get skinAstronaut => 'Astronaute';

  @override
  String get skinRacer => 'Pilote';

  @override
  String challengeLocked(int level) {
    return 'Le défi du jour s\'ouvre au niveau $level';
  }
}
