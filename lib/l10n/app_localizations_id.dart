// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Level $level';
  }

  @override
  String get boosterCrane => 'Derek';

  @override
  String get boosterRecolor => 'Acak Warna';

  @override
  String get boosterCraneHelp =>
      'Pilih bus mana saja di parkiran dan angkat langsung ke halte. Butuh satu tempat parkir kosong.';

  @override
  String get boosterRecolorHelp =>
      'Menukar warna bus di parkiran (hanya antar bus yang panjangnya sama).';

  @override
  String get boosterNeedFreeBay =>
      'Butuh satu tempat parkir kosong untuk memakai derek.';

  @override
  String get boosterNeedTwoBuses => 'Butuh minimal 2 bus di parkiran.';

  @override
  String get notEnoughCoins => 'Koin tidak cukup.';

  @override
  String get adNotReady => 'Iklan belum siap. Coba lagi dalam beberapa menit.';

  @override
  String get pickBusToCrane => 'Ketuk bus di parkiran untuk mengangkatnya';

  @override
  String get cancel => 'Batal';

  @override
  String get shopTitle => 'Toko';

  @override
  String get shopTabDeals => 'Promo';

  @override
  String get shopTabBoosters => 'Booster';

  @override
  String get shopTabBuses => 'Bus';

  @override
  String get shopTabPassengers => 'Penumpang';

  @override
  String get shopNotAvailableHere => 'Toko tidak tersedia di perangkat ini.';

  @override
  String get shopBoosterPack => 'Paket booster';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters tiap booster + $coins koin';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail =>
      'Tanpa iklan di antara level + 1 tempat VIP';

  @override
  String get shopOwned => 'Sudah dibeli';

  @override
  String get shopActive => 'Aktif';

  @override
  String get shopAdPrivacy => 'Privasi iklan';

  @override
  String get shopThanks => 'Terima kasih atas dukunganmu!';

  @override
  String get shopPending =>
      'Pembayaran tertunda. Kamu akan menerimanya setelah selesai.';

  @override
  String get shopFailed => 'Pembelian belum berhasil. Coba lagi nanti.';

  @override
  String get shopNotReady => 'Toko belum siap.';

  @override
  String get shopComingSoon => 'Segera hadir';

  @override
  String get shopComingSoonNote =>
      'Beberapa item belum dijual. Kembali lagi nanti ya!';

  @override
  String get shopBack => 'Kembali';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Kombo x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Promo mingguan';

  @override
  String get winTitle => 'Menang!';

  @override
  String get winSubtitle => 'Semua penumpang sudah berangkat.';

  @override
  String get winDoubleCoins => 'Gandakan koin';

  @override
  String get winNext => 'Level berikutnya';

  @override
  String get jamTitle => 'Macet!';

  @override
  String get jamBody =>
      'Halte penuh dan tidak ada bus di sana yang bisa mengangkut penumpang di tepi jalan.\nHidupkan lagi: halte mendapat 1 tempat parkir tambahan.';

  @override
  String jamStationMax(int bays) {
    return 'Halte sudah punya $bays tempat parkir.';
  }

  @override
  String get jamRevive => 'Hidupkan lagi';

  @override
  String get jamOrUseBooster => 'atau pakai booster di bawah';

  @override
  String get jamRestart => 'Main lagi';

  @override
  String get restartTitle => 'Main lagi level ini?';

  @override
  String get restartBody =>
      'Level dimulai dari awal. Booster dan koin yang terpakai tidak dikembalikan.';

  @override
  String unlockTitle(String name) {
    return 'Booster baru: $name';
  }

  @override
  String get unlockHoldHint =>
      'Tekan lama tombol booster untuk membaca ini lagi.';

  @override
  String unlockGift(int count) {
    return 'Hadiah $count kali pakai gratis.';
  }

  @override
  String get unlockPlay => 'Main';

  @override
  String get gameFull => 'PENUH!';

  @override
  String gameCombo(int count) {
    return 'KOMBO x$count!';
  }

  @override
  String get gameRoadFull => 'Jalan penuh!';

  @override
  String get gameStationFull => 'Halte penuh!';

  @override
  String homePlay(int level) {
    return 'Main · Level $level';
  }

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsSound => 'Efek suara';

  @override
  String get settingsSoundOff => 'Matikan efek suara';

  @override
  String get settingsSoundOn => 'Nyalakan efek suara';

  @override
  String get settingsMusic => 'Musik';

  @override
  String get settingsMusicOff => 'Matikan musik';

  @override
  String get settingsMusicOn => 'Nyalakan musik';

  @override
  String get settingsDone => 'Selesai';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageSystem => 'Bahasa ponsel';

  @override
  String get hudHome => 'Beranda';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Beli sekali, milikmu selamanya.';

  @override
  String get premiumBenefitsLink => 'Apa saja isinya?';

  @override
  String get premiumBenefitVip =>
      'Tempat VIP: tambah 1 tempat parkir di setiap level';

  @override
  String get premiumBenefitNoAds => 'Tanpa iklan di antara level';

  @override
  String get premiumBenefitRewarded => 'Iklan berhadiah hanya jika kamu mau';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Langsung dapat $coins koin';
  }

  @override
  String get boosterHelpTitle => 'Booster';

  @override
  String get boosterHelpOk => 'Mengerti';

  @override
  String get dailyTitle => 'Hadiah harian';

  @override
  String get dailySubtitle =>
      'Hadiah setiap hari, terbaik di hari 7. Terlewat sehari, kembali ke hari 1.';

  @override
  String dailyDay(int day) {
    return 'Hari $day';
  }

  @override
  String get dailyClaim => 'Ambil';

  @override
  String get dailyDouble => 'Ambil x2';

  @override
  String get dailyComeBack => 'Kembali besok untuk hadiah berikutnya.';

  @override
  String get updateReadyTitle => 'Versi baru!';

  @override
  String get updateReadyBody => 'Versi baru sudah diunduh.';

  @override
  String get updateReadyNote =>
      'Mulai ulang game untuk memasangnya. Progresmu tetap tersimpan.';

  @override
  String get updateRestart => 'Mulai ulang';

  @override
  String get updateLater => 'Nanti';

  @override
  String get settingsBusEffects => 'Efek bus';

  @override
  String get settingsScenery => 'Pemandangan';

  @override
  String get sceneryAuto => 'Otomatis';

  @override
  String get sceneryTime => 'Waktu';

  @override
  String get sceneryWeather => 'Cuaca';

  @override
  String get sceneryDay => 'Siang';

  @override
  String get sceneryDusk => 'Senja';

  @override
  String get sceneryNight => 'Malam';

  @override
  String get sceneryClear => 'Cerah';

  @override
  String get scenerySnow => 'Salju';

  @override
  String get sceneryAutoHint =>
      'Otomatis mengikuti jam ponsel; cuaca berganti tiap beberapa jam.';

  @override
  String get challengeTitle => 'Tantangan harian';

  @override
  String challengeHud(String date) {
    return 'Tantangan $date';
  }

  @override
  String challengePlay(int day) {
    return 'Main · Hari $day';
  }

  @override
  String get challengeDone => 'Tantangan selesai';

  @override
  String get challengeToday => 'Hari ini';

  @override
  String get challengeLegendDone => 'Selesai';

  @override
  String get challengeLegendMissed => 'Terlewat, bisa dimainkan';

  @override
  String get challengeLegendLocked => 'Belum';

  @override
  String get challengeHint =>
      'Mainkan hari yang terlewat bulan ini untuk mengumpulkan semua bintang dan memenangkan piala emas!';

  @override
  String get challengeBack => 'Kalender';

  @override
  String get cupsTitle => 'Koleksi piala';

  @override
  String get cupGold => 'Emas';

  @override
  String get cupSilver => 'Perak';

  @override
  String get cupBronze => 'Perunggu';

  @override
  String get cupsPlaying => 'Berlangsung';

  @override
  String get cupsFull => 'Bintang setiap hari!';

  @override
  String get mechanicNew => 'Mekanik baru';

  @override
  String get hiddenBusTitle => 'Bus misteri';

  @override
  String get hiddenBusHelp => 'Bus abu-abu bertanda ? menyembunyikan warnanya.';

  @override
  String get hiddenBusHint =>
      'Kosongkan jalan di depannya, warnanya akan terlihat. Lalu ketuk seperti bus lainnya.';

  @override
  String get lockedBusTitle => 'Bus terkunci';

  @override
  String get lockedBusHelp => 'Bus yang dirantai tidak bisa jalan.';

  @override
  String get lockedBusHint =>
      'Seorang penumpang memegang kuncinya di atas kepala. Saat ia naik bus, kunci itu membuka gemboknya.';

  @override
  String get jamLockedBody =>
      'Semua bus yang bisa keluar terkunci, dan tidak ada yang bisa naik untuk membawa kunci.\nAngkat bus terkunci dengan Derek, atau main lagi.';

  @override
  String get barrierTitle => 'Palang';

  @override
  String get barrierHelp =>
      'Palang merah putih menahan semua bus di belakangnya.';

  @override
  String get barrierHint =>
      'Seorang penumpang memegang kartu di atas kepala. Saat ia naik bus, kartu itu membuka palang dengan warna yang sama.';

  @override
  String get jamBarredBody =>
      'Semua bus yang bisa keluar tertahan palang, dan tidak ada yang bisa naik untuk membawa kartu.\nAngkat bus melewatinya dengan Derek, atau main lagi.';

  @override
  String get skinCity => 'Kota';

  @override
  String get skinRocket => 'Roket';

  @override
  String get skinRaceCar => 'Mobil balap';

  @override
  String get shopSkinWorn => 'Dipakai';

  @override
  String get shopSkinWear => 'Pakai';

  @override
  String get shopSkinOwned => 'Dimiliki';

  @override
  String get skinClassic => 'Klasik';

  @override
  String get skinAstronaut => 'Astronaut';

  @override
  String get skinRacer => 'Pembalap';

  @override
  String challengeLocked(int level) {
    return 'Tantangan harian terbuka di level $level';
  }
}
