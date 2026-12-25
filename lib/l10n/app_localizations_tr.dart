// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Bölüm $level';
  }

  @override
  String get boosterCrane => 'Vinç';

  @override
  String get boosterRecolor => 'Renk Karıştır';

  @override
  String get boosterCraneHelp =>
      'Otoparktan herhangi bir otobüsü seç ve doğrudan durağa taşı. Boş bir park yeri gerekir.';

  @override
  String get boosterRecolorHelp =>
      'Otoparktaki otobüslerin renklerini değiştirir (yalnızca aynı uzunluktaki otobüsler arasında).';

  @override
  String get boosterNeedFreeBay => 'Vinç için boş bir park yeri gerekir.';

  @override
  String get boosterNeedTwoBuses => 'Otoparkta en az 2 otobüs olmalı.';

  @override
  String get notEnoughCoins => 'Yeterli altın yok.';

  @override
  String get adNotReady =>
      'Reklam henüz hazır değil. Birkaç dakika sonra tekrar dene.';

  @override
  String get pickBusToCrane => 'Kaldırmak için otoparktaki bir otobüse dokun';

  @override
  String get cancel => 'İptal';

  @override
  String get shopTitle => 'Mağaza';

  @override
  String get shopTabDeals => 'Fırsatlar';

  @override
  String get shopTabBoosters => 'Güçlendirici';

  @override
  String get shopTabBuses => 'Otobüs';

  @override
  String get shopTabPassengers => 'Yolcu';

  @override
  String get shopNotAvailableHere => 'Mağaza bu cihazda kullanılamıyor.';

  @override
  String get shopBoosterPack => 'Güçlendirici paketi';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return 'Her güçlendiriciden $boosters + $coins altın';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail =>
      'Bölümler arasında reklam yok + 1 VIP park yeri';

  @override
  String get shopOwned => 'Satın alındı';

  @override
  String get shopActive => 'Etkin';

  @override
  String get shopAdPrivacy => 'Reklam gizliliği';

  @override
  String get shopThanks => 'Desteğin için teşekkürler!';

  @override
  String get shopPending =>
      'Ödeme bekleniyor. Tamamlanınca otomatik alacaksın.';

  @override
  String get shopFailed => 'Satın alma tamamlanmadı. Daha sonra tekrar dene.';

  @override
  String get shopNotReady => 'Mağaza henüz hazır değil.';

  @override
  String get shopComingSoon => 'Yakında';

  @override
  String get shopComingSoonNote =>
      'Bazı ürünler henüz satışta değil. Daha sonra tekrar bak!';

  @override
  String get shopBack => 'Geri';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Kombo x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Haftalık fırsat';

  @override
  String get winTitle => 'Kazandın!';

  @override
  String get winSubtitle => 'Tüm yolcular yola çıktı.';

  @override
  String get winDoubleCoins => 'Altını ikiye katla';

  @override
  String get winNext => 'Sonraki bölüm';

  @override
  String get jamTitle => 'Trafik sıkışıklığı!';

  @override
  String get jamBody =>
      'Durak dolu ve oradaki hiçbir otobüs kaldırımdaki yolcuları alamıyor.\nCanlan: durağa 1 park yeri eklenir.';

  @override
  String jamStationMax(int bays) {
    return 'Durakta zaten $bays park yeri var.';
  }

  @override
  String get jamRevive => 'Canlan';

  @override
  String get jamOrUseBooster => 'ya da aşağıdan bir güçlendirici kullan';

  @override
  String get jamRestart => 'Tekrar oyna';

  @override
  String get restartTitle => 'Bu seviye tekrar oynansın mı?';

  @override
  String get restartBody =>
      'Seviye baştan başlar. Harcanan güçlendiriciler ve altınlar geri verilmez.';

  @override
  String unlockTitle(String name) {
    return 'Yeni güçlendirici: $name';
  }

  @override
  String get unlockHoldHint =>
      'Bunu yeniden okumak için bir güçlendiriciye basılı tut.';

  @override
  String unlockGift(int count) {
    return 'Hediye: $count ücretsiz kullanım.';
  }

  @override
  String get unlockPlay => 'Oyna';

  @override
  String get gameFull => 'DOLU!';

  @override
  String gameCombo(int count) {
    return 'KOMBO x$count!';
  }

  @override
  String get gameRoadFull => 'Yol dolu!';

  @override
  String get gameStationFull => 'Durak dolu!';

  @override
  String homePlay(int level) {
    return 'Oyna · Seviye $level';
  }

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSound => 'Ses efektleri';

  @override
  String get settingsSoundOff => 'Efektleri kapat';

  @override
  String get settingsSoundOn => 'Efektleri aç';

  @override
  String get settingsMusic => 'Müzik';

  @override
  String get settingsMusicOff => 'Müziği kapat';

  @override
  String get settingsMusicOn => 'Müziği aç';

  @override
  String get settingsDone => 'Tamam';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get languageSystem => 'Telefonun dili';

  @override
  String get hudHome => 'Ana sayfa';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Bir kez al, sonsuza dek senin.';

  @override
  String get premiumBenefitsLink => 'Neler var?';

  @override
  String get premiumBenefitVip =>
      'VIP park yeri: her bölümde bir park yeri daha';

  @override
  String get premiumBenefitNoAds => 'Bölümler arasında reklam yok';

  @override
  String get premiumBenefitRewarded => 'Ödüllü reklamlar yalnızca istediğinde';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Hemen $coins altın kazan';
  }

  @override
  String get boosterHelpTitle => 'Güçlendiriciler';

  @override
  String get boosterHelpOk => 'Anladım';

  @override
  String get dailyTitle => 'Günlük ödül';

  @override
  String get dailySubtitle =>
      'Her gün bir hediye, en iyisi 7. günde. Bir gün kaçırırsan 1. güne dönersin.';

  @override
  String dailyDay(int day) {
    return '$day. gün';
  }

  @override
  String get dailyClaim => 'Al';

  @override
  String get dailyDouble => '2x al';

  @override
  String get dailyComeBack => 'Sonraki hediye için yarın gel.';

  @override
  String get updateReadyTitle => 'Yeni sürüm!';

  @override
  String get updateReadyBody => 'Yeni sürüm indirildi.';

  @override
  String get updateReadyNote =>
      'Yüklemek için oyunu yeniden başlat. İlerlemen korunur.';

  @override
  String get updateRestart => 'Yeniden başlat';

  @override
  String get updateLater => 'Sonra';

  @override
  String get settingsBusEffects => 'Otobüs efektleri';

  @override
  String get settingsScenery => 'Manzara';

  @override
  String get sceneryAuto => 'Otomatik';

  @override
  String get sceneryTime => 'Günün saati';

  @override
  String get sceneryWeather => 'Hava';

  @override
  String get sceneryDay => 'Gündüz';

  @override
  String get sceneryDusk => 'Akşam';

  @override
  String get sceneryNight => 'Gece';

  @override
  String get sceneryClear => 'Açık';

  @override
  String get scenerySnow => 'Kar';

  @override
  String get sceneryAutoHint =>
      'Otomatik, telefonun saatine uyar; hava birkaç saatte bir değişir.';

  @override
  String get challengeTitle => 'Günlük görev';

  @override
  String challengeHud(String date) {
    return 'Görev $date';
  }

  @override
  String challengePlay(int day) {
    return 'Oyna · Gün $day';
  }

  @override
  String get challengeDone => 'Görev tamamlandı';

  @override
  String get challengeToday => 'Bugün';

  @override
  String get challengeLegendDone => 'Bitti';

  @override
  String get challengeLegendMissed => 'Kaçırıldı, sonra oyna';

  @override
  String get challengeLegendLocked => 'Henüz değil';

  @override
  String get challengeHint =>
      'Ayın kaçırdığın günlerini oyna, yıldızları topla ve altın kupayı kazan!';

  @override
  String get challengeBack => 'Takvime dön';

  @override
  String get cupsTitle => 'Kupa koleksiyonu';

  @override
  String get cupGold => 'Altın';

  @override
  String get cupSilver => 'Gümüş';

  @override
  String get cupBronze => 'Bronz';

  @override
  String get cupsPlaying => 'Devam ediyor';

  @override
  String get cupsFull => 'Her gün bir yıldız!';

  @override
  String get mechanicNew => 'Yeni mekanik';

  @override
  String get hiddenBusTitle => 'Gizemli otobüs';

  @override
  String get hiddenBusHelp => 'Üzerinde ? olan gri otobüs rengini gizler.';

  @override
  String get hiddenBusHint =>
      'Önündeki yolu aç, rengini gösterir. Sonra diğer otobüsler gibi dokun.';

  @override
  String get lockedBusTitle => 'Kilitli otobüs';

  @override
  String get lockedBusHelp => 'Zincirli otobüs hareket etmez.';

  @override
  String get lockedBusHint =>
      'Bir yolcu anahtarı başının üstünde tutar. O yolcu bir otobüse binince anahtar kilidi açar.';

  @override
  String get jamLockedBody =>
      'Çıkabilecek her otobüs kilitli ve anahtar getirmek için kimse binemiyor.\nKilitli bir otobüsü Vinç ile kaldır ya da tekrar oyna.';

  @override
  String get barrierTitle => 'Bariyer';

  @override
  String get barrierHelp =>
      'Kırmızı beyaz bariyer arkasındaki her otobüsü durdurur.';

  @override
  String get barrierHint =>
      'Bir yolcu başının üstünde bir kart tutar. O yolcu bir otobüse binince kart aynı renkteki bariyeri açar.';

  @override
  String get jamBarredBody =>
      'Çıkabilecek her otobüs bir bariyerin arkasında ve kart getirmek için kimse binemiyor.\nBir otobüsü Vinç ile kaldır ya da tekrar oyna.';

  @override
  String get skinCity => 'Şehir';

  @override
  String get skinRocket => 'Roket';

  @override
  String get skinRaceCar => 'Yarış arabası';

  @override
  String get shopSkinWorn => 'Kullanılıyor';

  @override
  String get shopSkinWear => 'Kullan';

  @override
  String get shopSkinOwned => 'Sende var';

  @override
  String get skinClassic => 'Klasik';

  @override
  String get skinAstronaut => 'Astronot';

  @override
  String get skinRacer => 'Yarışçı';

  @override
  String challengeLocked(int level) {
    return 'Günlük görev $level. seviyede açılır';
  }
}
