// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Màn $level';
  }

  @override
  String get boosterCrane => 'Cẩu Xe';

  @override
  String get boosterRecolor => 'Xáo Màu';

  @override
  String get boosterCraneHelp =>
      'Chọn một xe bất kỳ trong bãi, cẩu thẳng ra trạm. Cần một chỗ đỗ trống.';

  @override
  String get boosterRecolorHelp =>
      'Đổi màu các xe trong bãi với nhau (chỉ giữa xe cùng độ dài).';

  @override
  String get boosterNeedFreeBay => 'Cần một chỗ đỗ trống để cẩu xe.';

  @override
  String get boosterNeedTwoBuses => 'Cần ít nhất 2 xe trong bãi.';

  @override
  String get notEnoughCoins => 'Không đủ xu.';

  @override
  String get adNotReady => 'Quảng cáo chưa sẵn sàng, thử lại sau ít phút.';

  @override
  String get pickBusToCrane => 'Chạm một xe trong bãi để cẩu';

  @override
  String get cancel => 'Huỷ';

  @override
  String get shopTitle => 'Cửa hàng';

  @override
  String get shopTabDeals => 'Ưu đãi';

  @override
  String get shopTabBoosters => 'Booster';

  @override
  String get shopTabBuses => 'Xe';

  @override
  String get shopTabPassengers => 'Khách';

  @override
  String get shopNotAvailableHere => 'Cửa hàng chưa sẵn sàng trên máy này.';

  @override
  String get shopBoosterPack => 'Gói booster';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters mỗi loại booster + $coins xu';
  }

  @override
  String get shopRemoveAds => 'Premium';

  @override
  String get shopRemoveAdsDetail =>
      'Không quảng cáo xen giữa các màn + 1 chỗ đỗ VIP';

  @override
  String get shopOwned => 'Đã mua';

  @override
  String get shopActive => 'Đã kích hoạt';

  @override
  String get shopAdPrivacy => 'Quyền riêng tư quảng cáo';

  @override
  String get shopThanks => 'Cảm ơn bạn đã ủng hộ!';

  @override
  String get shopPending => 'Đang chờ thanh toán, xong sẽ tự nhận.';

  @override
  String get shopFailed => 'Mua chưa thành công, thử lại sau.';

  @override
  String get shopNotReady => 'Cửa hàng chưa sẵn sàng.';

  @override
  String get shopComingSoon => 'Sắp có';

  @override
  String get shopComingSoonNote =>
      'Một số gói chưa mở bán, hãy quay lại sau nhé!';

  @override
  String get shopBack => 'Quay lại';

  @override
  String shopItemSingle(int count, String booster) {
    return 'x$count $booster';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'Combo x$count $booster';
  }

  @override
  String get shopWeeklyTitle => 'Ưu đãi tuần';

  @override
  String get winTitle => 'Thắng!';

  @override
  String get winSubtitle => 'Đã đưa hết khách đi.';

  @override
  String get winDoubleCoins => 'Nhân đôi xu';

  @override
  String get winNext => 'Màn tiếp';

  @override
  String get jamTitle => 'Kẹt xe!';

  @override
  String get jamBody =>
      'Trạm đầy, không xe nào đón được khách đang đứng sát lề.\nHồi sinh: trạm có thêm 1 chỗ đỗ.';

  @override
  String jamStationMax(int bays) {
    return 'Trạm đã đủ $bays chỗ đỗ.';
  }

  @override
  String get jamRevive => 'Hồi sinh';

  @override
  String get jamOrUseBooster => 'hoặc dùng booster bên dưới';

  @override
  String get jamRestart => 'Chơi lại';

  @override
  String get restartTitle => 'Chơi lại màn này?';

  @override
  String get restartBody =>
      'Màn sẽ bắt đầu lại từ đầu. Booster và xu đã dùng không được hoàn lại.';

  @override
  String unlockTitle(String name) {
    return 'Booster mới: $name';
  }

  @override
  String get unlockHoldHint => 'Nhấn giữ nút booster để xem lại giải thích.';

  @override
  String unlockGift(int count) {
    return 'Tặng bạn $count lượt dùng.';
  }

  @override
  String get unlockPlay => 'Chơi';

  @override
  String get gameFull => 'ĐẦY!';

  @override
  String gameCombo(int count) {
    return 'COMBO x$count!';
  }

  @override
  String get gameRoadFull => 'Đường đầy!';

  @override
  String get gameStationFull => 'Trạm đầy!';

  @override
  String homePlay(int level) {
    return 'Chơi · Màn $level';
  }

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsSound => 'Hiệu ứng âm thanh';

  @override
  String get settingsSoundOff => 'Tắt hiệu ứng âm thanh';

  @override
  String get settingsSoundOn => 'Bật hiệu ứng âm thanh';

  @override
  String get settingsMusic => 'Nhạc nền';

  @override
  String get settingsMusicOff => 'Tắt nhạc nền';

  @override
  String get settingsMusicOn => 'Bật nhạc nền';

  @override
  String get settingsDone => 'Xong';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo điện thoại';

  @override
  String get hudHome => 'Trang chủ';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumBody => 'Mua một lần, dùng mãi mãi.';

  @override
  String get premiumBenefitsLink => 'Gói có gì?';

  @override
  String get premiumBenefitVip => 'Chỗ đỗ VIP: thêm 1 chỗ đỗ ở mọi màn';

  @override
  String get premiumBenefitNoAds => 'Không còn quảng cáo xen giữa các màn';

  @override
  String get premiumBenefitRewarded =>
      'Quảng cáo có thưởng chỉ khi bạn muốn xem';

  @override
  String premiumBenefitCoins(int coins) {
    return 'Nhận ngay $coins xu';
  }

  @override
  String get boosterHelpTitle => 'Booster';

  @override
  String get boosterHelpOk => 'Đã hiểu';

  @override
  String get dailyTitle => 'Quà hằng ngày';

  @override
  String get dailySubtitle =>
      'Mỗi ngày một món quà, ngày 7 lớn nhất. Lỡ một ngày là quay lại ngày 1.';

  @override
  String dailyDay(int day) {
    return 'Ngày $day';
  }

  @override
  String get dailyClaim => 'Nhận';

  @override
  String get dailyDouble => 'Nhận x2';

  @override
  String get dailyComeBack => 'Quay lại vào ngày mai để nhận quà tiếp theo.';

  @override
  String get updateReadyTitle => 'Có bản mới!';

  @override
  String get updateReadyBody => 'Bản mới đã tải xong.';

  @override
  String get updateReadyNote =>
      'Mở lại game để cài đặt. Tiến độ của bạn vẫn được giữ.';

  @override
  String get updateRestart => 'Khởi động lại';

  @override
  String get updateLater => 'Để sau';

  @override
  String get settingsBusEffects => 'Hiệu ứng xe';

  @override
  String get settingsScenery => 'Cảnh vật';

  @override
  String get sceneryAuto => 'Tự động';

  @override
  String get sceneryTime => 'Thời gian';

  @override
  String get sceneryWeather => 'Thời tiết';

  @override
  String get sceneryDay => 'Ngày';

  @override
  String get sceneryDusk => 'Hoàng hôn';

  @override
  String get sceneryNight => 'Đêm';

  @override
  String get sceneryClear => 'Nắng';

  @override
  String get scenerySnow => 'Tuyết';

  @override
  String get sceneryAutoHint =>
      'Tự động: theo giờ điện thoại, thời tiết đổi vài giờ một lần.';

  @override
  String get challengeTitle => 'Thử thách hằng ngày';

  @override
  String challengeHud(String date) {
    return 'Thử thách $date';
  }

  @override
  String challengePlay(int day) {
    return 'Chơi · Ngày $day';
  }

  @override
  String get challengeDone => 'Đã hoàn thành thử thách';

  @override
  String get challengeToday => 'Hôm nay';

  @override
  String get challengeLegendDone => 'Đã xong';

  @override
  String get challengeLegendMissed => 'Bỏ lỡ, chơi bù được';

  @override
  String get challengeLegendLocked => 'Chưa tới';

  @override
  String get challengeHint =>
      'Chơi bù ngày bỏ lỡ trong tháng để đủ sao và nhận cúp vàng!';

  @override
  String get challengeBack => 'Về lịch';

  @override
  String get cupsTitle => 'Bộ sưu tập cúp';

  @override
  String get cupGold => 'Vàng';

  @override
  String get cupSilver => 'Bạc';

  @override
  String get cupBronze => 'Đồng';

  @override
  String get cupsPlaying => 'Đang chơi';

  @override
  String get cupsFull => 'Đủ sao cả tháng!';

  @override
  String get mechanicNew => 'Cơ chế mới';

  @override
  String get hiddenBusTitle => 'Xe bí ẩn';

  @override
  String get hiddenBusHelp => 'Xe xám có dấu ? chưa cho biết màu.';

  @override
  String get hiddenBusHint =>
      'Dọn đường trước mũi xe là xe lộ màu, rồi chạm như xe thường.';

  @override
  String get lockedBusTitle => 'Xe khoá';

  @override
  String get lockedBusHelp => 'Xe bị xích khoá thì không chạy được.';

  @override
  String get lockedBusHint =>
      'Một khách giơ chìa trên đầu. Khách đó lên xe là chìa bay tới mở khoá.';

  @override
  String get jamLockedBody =>
      'Mọi xe đi được đều đang khoá, và không khách nào lên xe để mang chìa tới.\nDùng Cẩu Xe nhấc một xe khoá, hoặc chơi lại.';

  @override
  String get barrierTitle => 'Barie';

  @override
  String get barrierHelp => 'Barie sọc đỏ trắng chặn mọi xe phía sau nó.';

  @override
  String get barrierHint =>
      'Một khách giơ thẻ từ trên đầu. Khách đó lên xe là thẻ bay tới mở barie cùng màu.';

  @override
  String get jamBarredBody =>
      'Mọi xe đi được đều bị barie chặn, và không khách nào lên xe để mang thẻ tới.\nDùng Cẩu Xe nhấc một xe qua barie, hoặc chơi lại.';

  @override
  String get skinCity => 'Thành phố';

  @override
  String get skinRocket => 'Tên lửa';

  @override
  String get skinRaceCar => 'Xe đua F1';

  @override
  String get shopSkinWorn => 'Đang dùng';

  @override
  String get shopSkinWear => 'Dùng';

  @override
  String get shopSkinOwned => 'Đã có';

  @override
  String get skinClassic => 'Mặc định';

  @override
  String get skinAstronaut => 'Phi hành gia';

  @override
  String get skinRacer => 'Tay đua';

  @override
  String challengeLocked(int level) {
    return 'Thử thách hằng ngày mở ở màn $level';
  }
}
