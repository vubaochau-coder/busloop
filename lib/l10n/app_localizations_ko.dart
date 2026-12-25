// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return '레벨 $level';
  }

  @override
  String get boosterCrane => '크레인';

  @override
  String get boosterRecolor => '색 섞기';

  @override
  String get boosterCraneHelp => '주차장의 아무 버스나 골라 정류장으로 바로 옮깁니다. 빈 주차칸이 필요합니다.';

  @override
  String get boosterRecolorHelp => '주차장 버스들의 색을 서로 바꿉니다(길이가 같은 버스끼리만).';

  @override
  String get boosterNeedFreeBay => '크레인을 쓰려면 빈 주차칸이 필요합니다.';

  @override
  String get boosterNeedTwoBuses => '주차장에 버스가 2대 이상 있어야 합니다.';

  @override
  String get notEnoughCoins => '코인이 부족합니다.';

  @override
  String get adNotReady => '광고가 아직 준비되지 않았습니다. 몇 분 뒤 다시 시도하세요.';

  @override
  String get pickBusToCrane => '옮길 버스를 주차장에서 탭하세요';

  @override
  String get cancel => '취소';

  @override
  String get shopTitle => '상점';

  @override
  String get shopTabDeals => '특가';

  @override
  String get shopTabBoosters => '부스터';

  @override
  String get shopTabBuses => '버스';

  @override
  String get shopTabPassengers => '승객';

  @override
  String get shopNotAvailableHere => '이 기기에서는 상점을 이용할 수 없습니다.';

  @override
  String get shopBoosterPack => '부스터 팩';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '부스터별 $boosters개 + $coins 코인';
  }

  @override
  String get shopRemoveAds => '프리미엄';

  @override
  String get shopRemoveAdsDetail => '레벨 사이 광고 없음 + VIP 정류칸 1개';

  @override
  String get shopOwned => '구매함';

  @override
  String get shopActive => '활성화됨';

  @override
  String get shopAdPrivacy => '광고 개인정보';

  @override
  String get shopThanks => '응원해 주셔서 감사합니다!';

  @override
  String get shopPending => '결제 대기 중입니다. 완료되면 자동으로 받습니다.';

  @override
  String get shopFailed => '구매하지 못했습니다. 나중에 다시 시도하세요.';

  @override
  String get shopNotReady => '상점이 아직 준비되지 않았습니다.';

  @override
  String get shopComingSoon => '출시 예정';

  @override
  String get shopComingSoonNote => '아직 판매하지 않는 상품이 있어요. 나중에 다시 확인해 주세요!';

  @override
  String get shopBack => '뒤로';

  @override
  String shopItemSingle(int count, String booster) {
    return '$booster x$count';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return '묶음 $booster x$count';
  }

  @override
  String get shopWeeklyTitle => '주간 특가';

  @override
  String get winTitle => '클리어!';

  @override
  String get winSubtitle => '승객이 모두 출발했습니다.';

  @override
  String get winDoubleCoins => '코인 2배';

  @override
  String get winNext => '다음 레벨';

  @override
  String get jamTitle => '교통 체증!';

  @override
  String get jamBody =>
      '정류장이 꽉 차서 연석의 승객을 태울 수 있는 버스가 없습니다.\n부활: 정류장에 주차칸이 1개 늘어납니다.';

  @override
  String jamStationMax(int bays) {
    return '정류장 주차칸이 이미 $bays개입니다.';
  }

  @override
  String get jamRevive => '부활';

  @override
  String get jamOrUseBooster => '또는 아래 부스터 사용';

  @override
  String get jamRestart => '다시 하기';

  @override
  String get restartTitle => '이 레벨을 다시 할까요?';

  @override
  String get restartBody => '레벨이 처음부터 시작됩니다. 사용한 부스터와 코인은 돌려받지 못합니다.';

  @override
  String unlockTitle(String name) {
    return '새 부스터: $name';
  }

  @override
  String get unlockHoldHint => '부스터 버튼을 길게 누르면 다시 볼 수 있어요.';

  @override
  String unlockGift(int count) {
    return '$count회 무료 사용을 드려요.';
  }

  @override
  String get unlockPlay => '플레이';

  @override
  String get gameFull => '만원!';

  @override
  String gameCombo(int count) {
    return '콤보 x$count!';
  }

  @override
  String get gameRoadFull => '도로 만차!';

  @override
  String get gameStationFull => '정류장 만차!';

  @override
  String homePlay(int level) {
    return '플레이 · 레벨 $level';
  }

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSound => '효과음';

  @override
  String get settingsSoundOff => '효과음 끄기';

  @override
  String get settingsSoundOn => '효과음 켜기';

  @override
  String get settingsMusic => '배경 음악';

  @override
  String get settingsMusicOff => '배경 음악 끄기';

  @override
  String get settingsMusicOn => '배경 음악 켜기';

  @override
  String get settingsDone => '완료';

  @override
  String get settingsLanguage => '언어';

  @override
  String get languageSystem => '휴대폰 언어';

  @override
  String get hudHome => '홈';

  @override
  String get premiumTitle => '프리미엄';

  @override
  String get premiumBody => '한 번 구매로 영구 이용.';

  @override
  String get premiumBenefitsLink => '무엇이 포함되나요?';

  @override
  String get premiumBenefitVip => 'VIP 정류칸: 모든 레벨에서 정류칸 1개 추가';

  @override
  String get premiumBenefitNoAds => '레벨 사이 광고 없음';

  @override
  String get premiumBenefitRewarded => '보상 광고는 원할 때만';

  @override
  String premiumBenefitCoins(int coins) {
    return '즉시 $coins 코인 지급';
  }

  @override
  String get boosterHelpTitle => '부스터';

  @override
  String get boosterHelpOk => '확인';

  @override
  String get dailyTitle => '일일 보상';

  @override
  String get dailySubtitle => '매일 선물, 7일차가 가장 커요. 하루라도 놓치면 1일차부터 다시 시작해요.';

  @override
  String dailyDay(int day) {
    return '$day일차';
  }

  @override
  String get dailyClaim => '받기';

  @override
  String get dailyDouble => '2배 받기';

  @override
  String get dailyComeBack => '다음 선물은 내일 받으세요.';

  @override
  String get updateReadyTitle => '새 버전!';

  @override
  String get updateReadyBody => '새 버전을 다운로드했습니다.';

  @override
  String get updateReadyNote => '게임을 다시 시작하면 설치됩니다. 진행 상황은 그대로 유지됩니다.';

  @override
  String get updateRestart => '다시 시작';

  @override
  String get updateLater => '나중에';

  @override
  String get settingsBusEffects => '버스 효과';

  @override
  String get settingsScenery => '풍경';

  @override
  String get sceneryAuto => '자동';

  @override
  String get sceneryTime => '시간대';

  @override
  String get sceneryWeather => '날씨';

  @override
  String get sceneryDay => '낮';

  @override
  String get sceneryDusk => '저녁';

  @override
  String get sceneryNight => '밤';

  @override
  String get sceneryClear => '맑음';

  @override
  String get scenerySnow => '눈';

  @override
  String get sceneryAutoHint => '자동: 휴대폰 시간을 따르며 날씨는 몇 시간마다 바뀝니다.';

  @override
  String get challengeTitle => '일일 챌린지';

  @override
  String challengeHud(String date) {
    return '챌린지 $date';
  }

  @override
  String challengePlay(int day) {
    return '플레이 · $day일';
  }

  @override
  String get challengeDone => '챌린지 완료';

  @override
  String get challengeToday => '오늘';

  @override
  String get challengeLegendDone => '완료';

  @override
  String get challengeLegendMissed => '놓침, 나중에 가능';

  @override
  String get challengeLegendLocked => '아직';

  @override
  String get challengeHint => '이번 달 놓친 날을 플레이해 별을 모두 모으고 금 트로피를 받으세요!';

  @override
  String get challengeBack => '달력';

  @override
  String get cupsTitle => '트로피 컬렉션';

  @override
  String get cupGold => '금';

  @override
  String get cupSilver => '은';

  @override
  String get cupBronze => '동';

  @override
  String get cupsPlaying => '진행 중';

  @override
  String get cupsFull => '매일 별 획득!';

  @override
  String get mechanicNew => '새로운 규칙';

  @override
  String get hiddenBusTitle => '미스터리 버스';

  @override
  String get hiddenBusHelp => '?가 붙은 회색 버스는 색을 숨기고 있어요.';

  @override
  String get hiddenBusHint => '앞길을 비우면 색이 드러나요. 그다음 다른 버스처럼 탭하세요.';

  @override
  String get lockedBusTitle => '잠긴 버스';

  @override
  String get lockedBusHelp => '사슬에 묶인 버스는 움직이지 않아요.';

  @override
  String get lockedBusHint =>
      '승객 한 명이 머리 위에 열쇠를 들고 있어요. 그 승객이 버스에 타면 열쇠가 자물쇠를 열어요.';

  @override
  String get jamLockedBody =>
      '나갈 수 있는 버스가 모두 잠겨 있고, 열쇠를 가져올 승객도 탈 수 없습니다.\n크레인으로 잠긴 버스를 들어 올리거나 다시 하세요.';

  @override
  String get barrierTitle => '차단기';

  @override
  String get barrierHelp => '빨간색과 흰색 차단기는 그 뒤의 버스를 모두 막아요.';

  @override
  String get barrierHint =>
      '승객 한 명이 머리 위에 카드를 들고 있어요. 그 승객이 버스에 타면 카드가 같은 색 차단기를 열어요.';

  @override
  String get jamBarredBody =>
      '나갈 수 있는 버스가 모두 차단기에 막혀 있고, 카드를 가져올 승객도 탈 수 없습니다.\n크레인으로 버스를 들어 올리거나 다시 하세요.';

  @override
  String get skinCity => '시티';

  @override
  String get skinRocket => '로켓';

  @override
  String get skinRaceCar => '레이싱카';

  @override
  String get shopSkinWorn => '사용 중';

  @override
  String get shopSkinWear => '사용';

  @override
  String get shopSkinOwned => '보유 중';

  @override
  String get skinClassic => '클래식';

  @override
  String get skinAstronaut => '우주비행사';

  @override
  String get skinRacer => '레이서';

  @override
  String challengeLocked(int level) {
    return '일일 챌린지는 레벨 $level에서 열려요';
  }
}
