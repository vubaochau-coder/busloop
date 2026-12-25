// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Nível $level';
  }

  @override
  String get boosterCrane => 'Guindaste';

  @override
  String get boosterRecolor => 'Trocar cores';

  @override
  String get boosterCraneHelp =>
      'Escolha qualquer ônibus do estacionamento e leve-o direto para a parada. Precisa de uma vaga livre.';

  @override
  String get boosterRecolorHelp =>
      'Troca as cores dos ônibus do estacionamento (só entre ônibus do mesmo tamanho).';

  @override
  String get boosterNeedFreeBay =>
      'Você precisa de uma vaga livre para usar o guindaste.';

  @override
  String get boosterNeedTwoBuses =>
      'Você precisa de pelo menos 2 ônibus no estacionamento.';

  @override
  String get notEnoughCoins => 'Moedas insuficientes.';

  @override
  String get adNotReady =>
      'O anúncio ainda não está pronto. Tente de novo em alguns minutos.';

  @override
  String get pickBusToCrane =>
      'Toque em um ônibus do estacionamento para levantá-lo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get shopTitle => 'Loja';

  @override
  String get shopTabDeals => 'Ofertas';

  @override
  String get shopTabBoosters => 'Reforços';

  @override
  String get shopTabBuses => 'Ônibus';

  @override
  String get shopTabPassengers => 'Passageiros';

  @override
  String get shopNotAvailableHere =>
      'A loja não está disponível neste aparelho.';

  @override
  String get shopBoosterPack => 'Pacote de reforços';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters de cada reforço + $coins moedas';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail => 'Sem anúncios entre os níveis + 1 vaga VIP';

  @override
  String get shopOwned => 'Comprado';

  @override
  String get shopActive => 'Ativo';

  @override
  String get shopAdPrivacy => 'Privacidade de anúncios';

  @override
  String get shopThanks => 'Obrigado pelo apoio!';

  @override
  String get shopPending =>
      'Pagamento pendente. Você receberá quando for concluído.';

  @override
  String get shopFailed => 'A compra não foi concluída. Tente mais tarde.';

  @override
  String get shopNotReady => 'A loja ainda não está pronta.';

  @override
  String get shopComingSoon => 'Em breve';

  @override
  String get shopComingSoonNote =>
      'Alguns itens ainda não estão à venda. Volte mais tarde!';

  @override
  String get shopBack => 'Voltar';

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
  String get winTitle => 'Você venceu!';

  @override
  String get winSubtitle => 'Todos os passageiros estão a caminho.';

  @override
  String get winDoubleCoins => 'Dobrar moedas';

  @override
  String get winNext => 'Próximo nível';

  @override
  String get jamTitle => 'Engarrafamento!';

  @override
  String get jamBody =>
      'A parada está cheia e nenhum ônibus nela pode levar os passageiros da calçada.\nReviver: a parada ganha 1 vaga a mais.';

  @override
  String jamStationMax(int bays) {
    return 'A parada já tem $bays vagas.';
  }

  @override
  String get jamRevive => 'Reviver';

  @override
  String get jamOrUseBooster => 'ou use um reforço abaixo';

  @override
  String get jamRestart => 'Jogar de novo';

  @override
  String get restartTitle => 'Jogar este nível de novo?';

  @override
  String get restartBody =>
      'O nível recomeça do início. Reforços e moedas gastos não são devolvidos.';

  @override
  String unlockTitle(String name) {
    return 'Novo reforço: $name';
  }

  @override
  String get unlockHoldHint =>
      'Toque e segure um reforço para ler isto de novo.';

  @override
  String unlockGift(int count) {
    return 'Ganhe $count usos grátis.';
  }

  @override
  String get unlockPlay => 'Jogar';

  @override
  String get gameFull => 'CHEIO!';

  @override
  String gameCombo(int count) {
    return 'COMBO x$count!';
  }

  @override
  String get gameRoadFull => 'Rua cheia!';

  @override
  String get gameStationFull => 'Parada cheia!';

  @override
  String homePlay(int level) {
    return 'Jogar · Nível $level';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsSound => 'Efeitos sonoros';

  @override
  String get settingsSoundOff => 'Desativar efeitos';

  @override
  String get settingsSoundOn => 'Ativar efeitos';

  @override
  String get settingsMusic => 'Música';

  @override
  String get settingsMusicOff => 'Desativar música';

  @override
  String get settingsMusicOn => 'Ativar música';

  @override
  String get settingsDone => 'Pronto';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get languageSystem => 'Idioma do celular';

  @override
  String get hudHome => 'Início';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Compre uma vez, seu para sempre.';

  @override
  String get premiumBenefitsLink => 'O que inclui?';

  @override
  String get premiumBenefitVip => 'Vaga VIP: uma vaga a mais em cada nível';

  @override
  String get premiumBenefitNoAds => 'Sem anúncios entre os níveis';

  @override
  String get premiumBenefitRewarded =>
      'Anúncios com prêmio só quando você quiser';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Ganhe $coins moedas na hora';
  }

  @override
  String get boosterHelpTitle => 'Reforços';

  @override
  String get boosterHelpOk => 'Entendi';

  @override
  String get dailyTitle => 'Prêmio diário';

  @override
  String get dailySubtitle =>
      'Um presente por dia, o melhor no dia 7. Perdeu um dia, volta ao dia 1.';

  @override
  String dailyDay(int day) {
    return 'Dia $day';
  }

  @override
  String get dailyClaim => 'Pegar';

  @override
  String get dailyDouble => 'Pegar x2';

  @override
  String get dailyComeBack => 'Volte amanhã para o próximo presente.';

  @override
  String get updateReadyTitle => 'Nova versão!';

  @override
  String get updateReadyBody => 'A nova versão já foi baixada.';

  @override
  String get updateReadyNote =>
      'Reinicie o jogo para instalar. Seu progresso é mantido.';

  @override
  String get updateRestart => 'Reiniciar';

  @override
  String get updateLater => 'Depois';

  @override
  String get settingsBusEffects => 'Efeitos dos ônibus';

  @override
  String get settingsScenery => 'Cenário';

  @override
  String get sceneryAuto => 'Auto';

  @override
  String get sceneryTime => 'Hora do dia';

  @override
  String get sceneryWeather => 'Clima';

  @override
  String get sceneryDay => 'Dia';

  @override
  String get sceneryDusk => 'Entardecer';

  @override
  String get sceneryNight => 'Noite';

  @override
  String get sceneryClear => 'Limpo';

  @override
  String get scenerySnow => 'Neve';

  @override
  String get sceneryAutoHint =>
      'Auto segue o relógio do celular; o clima muda a cada poucas horas.';

  @override
  String get challengeTitle => 'Desafio diário';

  @override
  String challengeHud(String date) {
    return 'Desafio $date';
  }

  @override
  String challengePlay(int day) {
    return 'Jogar · Dia $day';
  }

  @override
  String get challengeDone => 'Desafio concluído';

  @override
  String get challengeToday => 'Hoje';

  @override
  String get challengeLegendDone => 'Feito';

  @override
  String get challengeLegendMissed => 'Perdido, jogue depois';

  @override
  String get challengeLegendLocked => 'Ainda não';

  @override
  String get challengeHint =>
      'Jogue os dias perdidos do mês para enchê-lo de estrelas e ganhar a taça de ouro!';

  @override
  String get challengeBack => 'Calendário';

  @override
  String get cupsTitle => 'Coleção de taças';

  @override
  String get cupGold => 'Ouro';

  @override
  String get cupSilver => 'Prata';

  @override
  String get cupBronze => 'Bronze';

  @override
  String get cupsPlaying => 'Em andamento';

  @override
  String get cupsFull => 'Uma estrela por dia!';

  @override
  String get mechanicNew => 'Nova mecânica';

  @override
  String get hiddenBusTitle => 'Ônibus misterioso';

  @override
  String get hiddenBusHelp => 'Um ônibus cinza com ? esconde a cor.';

  @override
  String get hiddenBusHint =>
      'Libere o caminho à frente dele e ele mostra a cor. Depois toque nele como em qualquer ônibus.';

  @override
  String get lockedBusTitle => 'Ônibus trancado';

  @override
  String get lockedBusHelp => 'Um ônibus acorrentado não anda.';

  @override
  String get lockedBusHint =>
      'Um passageiro leva a chave sobre a cabeça. Quando ele entra num ônibus, a chave abre o cadeado.';

  @override
  String get jamLockedBody =>
      'Todos os ônibus que podem sair estão trancados e ninguém pode embarcar para trazer uma chave.\nUse o Guindaste para levantar um ônibus trancado ou jogue de novo.';

  @override
  String get barrierTitle => 'Cancela';

  @override
  String get barrierHelp =>
      'Uma cancela vermelha e branca para todos os ônibus atrás dela.';

  @override
  String get barrierHint =>
      'Um passageiro leva um cartão sobre a cabeça. Quando ele entra num ônibus, o cartão abre a cancela da mesma cor.';

  @override
  String get jamBarredBody =>
      'Todos os ônibus que podem sair estão presos atrás de uma cancela e ninguém pode embarcar para trazer um cartão.\nUse o Guindaste para levantar um ônibus por cima ou jogue de novo.';

  @override
  String get skinCity => 'Cidade';

  @override
  String get skinRocket => 'Foguete';

  @override
  String get skinRaceCar => 'Carro de corrida';

  @override
  String get shopSkinWorn => 'Em uso';

  @override
  String get shopSkinWear => 'Usar';

  @override
  String get shopSkinOwned => 'Obtida';

  @override
  String get skinClassic => 'Clássico';

  @override
  String get skinAstronaut => 'Astronauta';

  @override
  String get skinRacer => 'Piloto';

  @override
  String challengeLocked(int level) {
    return 'O desafio diário abre no nível $level';
  }
}
