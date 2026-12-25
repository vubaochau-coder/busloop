// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'ด่าน $level';
  }

  @override
  String get boosterCrane => 'เครน';

  @override
  String get boosterRecolor => 'สลับสี';

  @override
  String get boosterCraneHelp =>
      'เลือกรถบัสคันใดก็ได้ในลานจอด แล้วยกไปที่ป้ายได้ทันที ต้องมีช่องจอดว่าง';

  @override
  String get boosterRecolorHelp => 'สลับสีรถบัสในลานจอด (เฉพาะรถที่ยาวเท่ากัน)';

  @override
  String get boosterNeedFreeBay => 'ต้องมีช่องจอดว่างจึงจะใช้เครนได้';

  @override
  String get boosterNeedTwoBuses => 'ต้องมีรถบัสในลานจอดอย่างน้อย 2 คัน';

  @override
  String get notEnoughCoins => 'เหรียญไม่พอ';

  @override
  String get adNotReady => 'โฆษณายังไม่พร้อม ลองใหม่อีกครั้งในไม่กี่นาที';

  @override
  String get pickBusToCrane => 'แตะรถบัสในลานจอดเพื่อยก';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get shopTitle => 'ร้านค้า';

  @override
  String get shopTabDeals => 'ดีล';

  @override
  String get shopTabBoosters => 'บูสเตอร์';

  @override
  String get shopTabBuses => 'รถบัส';

  @override
  String get shopTabPassengers => 'ผู้โดยสาร';

  @override
  String get shopNotAvailableHere => 'ร้านค้าใช้ไม่ได้บนอุปกรณ์นี้';

  @override
  String get shopBoosterPack => 'แพ็กบูสเตอร์';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return 'บูสเตอร์ละ $boosters + $coins เหรียญ';
  }

  @override
  String get shopRemoveAds => 'พรีเมียม';

  @override
  String get shopRemoveAdsDetail =>
      'ไม่มีโฆษณาระหว่างด่าน + ช่องจอด VIP 1 ช่อง';

  @override
  String get shopOwned => 'ซื้อแล้ว';

  @override
  String get shopActive => 'เปิดใช้งานแล้ว';

  @override
  String get shopAdPrivacy => 'ความเป็นส่วนตัวของโฆษณา';

  @override
  String get shopThanks => 'ขอบคุณที่สนับสนุน!';

  @override
  String get shopPending => 'รอการชำระเงิน จะได้รับเมื่อเสร็จสิ้น';

  @override
  String get shopFailed => 'การซื้อไม่สำเร็จ ลองใหม่ภายหลัง';

  @override
  String get shopNotReady => 'ร้านค้ายังไม่พร้อม';

  @override
  String get shopComingSoon => 'เร็วๆ นี้';

  @override
  String get shopComingSoonNote =>
      'บางรายการยังไม่เปิดขาย กลับมาดูใหม่ภายหลังนะ';

  @override
  String get shopBack => 'กลับ';

  @override
  String shopItemSingle(int count, String booster) {
    return '$booster x$count';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'คอมโบ $booster x$count';
  }

  @override
  String get shopWeeklyTitle => 'ดีลประจำสัปดาห์';

  @override
  String get winTitle => 'ชนะ!';

  @override
  String get winSubtitle => 'ผู้โดยสารทุกคนออกเดินทางแล้ว';

  @override
  String get winDoubleCoins => 'เหรียญสองเท่า';

  @override
  String get winNext => 'ด่านถัดไป';

  @override
  String get jamTitle => 'รถติด!';

  @override
  String get jamBody =>
      'ป้ายเต็มและไม่มีรถบัสคันไหนรับผู้โดยสารริมขอบทางได้\nชุบชีวิต: ป้ายได้ช่องจอดเพิ่ม 1 ช่อง';

  @override
  String jamStationMax(int bays) {
    return 'ป้ายมีช่องจอด $bays ช่องแล้ว';
  }

  @override
  String get jamRevive => 'ชุบชีวิต';

  @override
  String get jamOrUseBooster => 'หรือใช้บูสเตอร์ด้านล่าง';

  @override
  String get jamRestart => 'เล่นอีกครั้ง';

  @override
  String get restartTitle => 'เล่นด่านนี้อีกครั้ง?';

  @override
  String get restartBody =>
      'ด่านจะเริ่มใหม่ตั้งแต่ต้น บูสเตอร์และเหรียญที่ใช้ไปจะไม่คืน';

  @override
  String unlockTitle(String name) {
    return 'บูสเตอร์ใหม่: $name';
  }

  @override
  String get unlockHoldHint => 'กดค้างที่ปุ่มบูสเตอร์เพื่ออ่านอีกครั้ง';

  @override
  String unlockGift(int count) {
    return 'รับฟรี $count ครั้ง';
  }

  @override
  String get unlockPlay => 'เล่น';

  @override
  String get gameFull => 'เต็ม!';

  @override
  String gameCombo(int count) {
    return 'คอมโบ x$count!';
  }

  @override
  String get gameRoadFull => 'ถนนเต็ม!';

  @override
  String get gameStationFull => 'ป้ายเต็ม!';

  @override
  String homePlay(int level) {
    return 'เล่น · ด่าน $level';
  }

  @override
  String get settingsTitle => 'การตั้งค่า';

  @override
  String get settingsSound => 'เสียงประกอบ';

  @override
  String get settingsSoundOff => 'ปิดเสียงประกอบ';

  @override
  String get settingsSoundOn => 'เปิดเสียงประกอบ';

  @override
  String get settingsMusic => 'เพลง';

  @override
  String get settingsMusicOff => 'ปิดเพลง';

  @override
  String get settingsMusicOn => 'เปิดเพลง';

  @override
  String get settingsDone => 'เสร็จ';

  @override
  String get settingsLanguage => 'ภาษา';

  @override
  String get languageSystem => 'ตามภาษาโทรศัพท์';

  @override
  String get hudHome => 'หน้าหลัก';

  @override
  String get premiumTitle => 'พรีเมียม';

  @override
  String get premiumBody => 'ซื้อครั้งเดียว ใช้ได้ตลอดไป';

  @override
  String get premiumBenefitsLink => 'มีอะไรบ้าง?';

  @override
  String get premiumBenefitVip => 'ช่องจอด VIP: เพิ่ม 1 ช่องจอดทุกด่าน';

  @override
  String get premiumBenefitNoAds => 'ไม่มีโฆษณาระหว่างด่าน';

  @override
  String get premiumBenefitRewarded => 'โฆษณารับรางวัลเฉพาะเมื่อคุณต้องการ';

  @override
  String premiumBenefitCoins(int coins) {
    return 'รับทันที $coins เหรียญ';
  }

  @override
  String get boosterHelpTitle => 'บูสเตอร์';

  @override
  String get boosterHelpOk => 'เข้าใจแล้ว';

  @override
  String get dailyTitle => 'รางวัลประจำวัน';

  @override
  String get dailySubtitle =>
      'ของขวัญทุกวัน ดีที่สุดในวันที่ 7 พลาดหนึ่งวันจะเริ่มใหม่ที่วันที่ 1';

  @override
  String dailyDay(int day) {
    return 'วันที่ $day';
  }

  @override
  String get dailyClaim => 'รับ';

  @override
  String get dailyDouble => 'รับ x2';

  @override
  String get dailyComeBack => 'กลับมาพรุ่งนี้เพื่อรับของขวัญถัดไป';

  @override
  String get updateReadyTitle => 'เวอร์ชันใหม่!';

  @override
  String get updateReadyBody => 'ดาวน์โหลดเวอร์ชันใหม่เสร็จแล้ว';

  @override
  String get updateReadyNote =>
      'เริ่มเกมใหม่เพื่อติดตั้ง ความคืบหน้าของคุณยังอยู่ครบ';

  @override
  String get updateRestart => 'เริ่มใหม่';

  @override
  String get updateLater => 'ไว้ทีหลัง';

  @override
  String get settingsBusEffects => 'เอฟเฟกต์รถบัส';

  @override
  String get settingsScenery => 'ทิวทัศน์';

  @override
  String get sceneryAuto => 'อัตโนมัติ';

  @override
  String get sceneryTime => 'ช่วงเวลา';

  @override
  String get sceneryWeather => 'สภาพอากาศ';

  @override
  String get sceneryDay => 'กลางวัน';

  @override
  String get sceneryDusk => 'พลบค่ำ';

  @override
  String get sceneryNight => 'กลางคืน';

  @override
  String get sceneryClear => 'แจ่มใส';

  @override
  String get scenerySnow => 'หิมะ';

  @override
  String get sceneryAutoHint =>
      'อัตโนมัติ: ตามเวลาในโทรศัพท์ สภาพอากาศเปลี่ยนทุกไม่กี่ชั่วโมง';

  @override
  String get challengeTitle => 'ภารกิจประจำวัน';

  @override
  String challengeHud(String date) {
    return 'ภารกิจ $date';
  }

  @override
  String challengePlay(int day) {
    return 'เล่น · วันที่ $day';
  }

  @override
  String get challengeDone => 'ทำภารกิจครบแล้ว';

  @override
  String get challengeToday => 'วันนี้';

  @override
  String get challengeLegendDone => 'ผ่านแล้ว';

  @override
  String get challengeLegendMissed => 'พลาดไป เล่นย้อนหลังได้';

  @override
  String get challengeLegendLocked => 'ยังไม่ถึง';

  @override
  String get challengeHint =>
      'เล่นวันที่พลาดในเดือนนี้ให้ครบทุกดาว แล้วรับถ้วยทอง!';

  @override
  String get challengeBack => 'ปฏิทิน';

  @override
  String get cupsTitle => 'คอลเลกชันถ้วย';

  @override
  String get cupGold => 'ทอง';

  @override
  String get cupSilver => 'เงิน';

  @override
  String get cupBronze => 'ทองแดง';

  @override
  String get cupsPlaying => 'กำลังเล่น';

  @override
  String get cupsFull => 'ได้ดาวครบทุกวัน!';

  @override
  String get mechanicNew => 'กลไกใหม่';

  @override
  String get hiddenBusTitle => 'รถบัสปริศนา';

  @override
  String get hiddenBusHelp => 'รถบัสสีเทาที่มี ? ซ่อนสีของมันไว้';

  @override
  String get hiddenBusHint =>
      'เคลียร์ทางด้านหน้าแล้วรถจะเผยสี จากนั้นแตะเหมือนรถบัสคันอื่น';

  @override
  String get lockedBusTitle => 'รถบัสติดกุญแจ';

  @override
  String get lockedBusHelp => 'รถบัสที่ถูกล่ามโซ่จะไม่ขยับ';

  @override
  String get lockedBusHint =>
      'ผู้โดยสารคนหนึ่งชูกุญแจไว้เหนือหัว เมื่อเขาขึ้นรถบัส กุญแจจะไขแม่กุญแจ';

  @override
  String get jamLockedBody =>
      'รถบัสทุกคันที่ออกได้ติดกุญแจอยู่ และไม่มีใครขึ้นรถเพื่อนำกุญแจมาได้\nใช้เครนยกรถบัสที่ติดกุญแจ หรือเล่นอีกครั้ง';

  @override
  String get barrierTitle => 'ไม้กั้น';

  @override
  String get barrierHelp => 'ไม้กั้นสีแดงขาวกั้นรถบัสทุกคันที่อยู่ข้างหลัง';

  @override
  String get barrierHint =>
      'ผู้โดยสารคนหนึ่งชูบัตรไว้เหนือหัว เมื่อเขาขึ้นรถบัส บัตรจะเปิดไม้กั้นสีเดียวกัน';

  @override
  String get jamBarredBody =>
      'รถบัสทุกคันที่ออกได้ติดไม้กั้นอยู่ และไม่มีใครขึ้นรถเพื่อนำบัตรมาได้\nใช้เครนยกรถบัสข้ามไป หรือเล่นอีกครั้ง';

  @override
  String get skinCity => 'เมือง';

  @override
  String get skinRocket => 'จรวด';

  @override
  String get skinRaceCar => 'รถแข่ง';

  @override
  String get shopSkinWorn => 'ใช้อยู่';

  @override
  String get shopSkinWear => 'ใช้';

  @override
  String get shopSkinOwned => 'มีแล้ว';

  @override
  String get skinClassic => 'คลาสสิก';

  @override
  String get skinAstronaut => 'นักบินอวกาศ';

  @override
  String get skinRacer => 'นักแข่ง';

  @override
  String challengeLocked(int level) {
    return 'ภารกิจประจำวันเปิดที่ด่าน $level';
  }
}
