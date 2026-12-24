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
  String get shopCoinSection => 'Altın harca';

  @override
  String get shopSingleTitle => 'Tekli güçlendiriciler';

  @override
  String get shopSingleDetail => 'Tek tek al';

  @override
  String get shopComboTitle => 'Kombolar';

  @override
  String shopComboDetail(int count, int percent) {
    return 'Aynı türden $count, %$percent tasarruf';
  }

  @override
  String get shopWeeklyTitle => 'Haftalık fırsat';

  @override
  String shopWeeklyDetail(int percent) {
    return '%$percent indirim, her birinden haftada bir';
  }

  @override
  String shopWeeklyWait(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün kaldı',
    );
    return '$_temp0';
  }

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
}
