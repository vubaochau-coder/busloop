// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return '第 $level 关';
  }

  @override
  String get boosterCrane => '吊车';

  @override
  String get boosterRecolor => '换色';

  @override
  String get boosterCraneHelp => '选择停车场里的任意一辆巴士，直接吊到车站。需要一个空车位。';

  @override
  String get boosterRecolorHelp => '交换停车场里巴士的颜色（只在长度相同的巴士之间）。';

  @override
  String get boosterNeedFreeBay => '需要一个空车位才能使用吊车。';

  @override
  String get boosterNeedTwoBuses => '停车场里至少要有 2 辆巴士。';

  @override
  String get notEnoughCoins => '金币不足。';

  @override
  String get adNotReady => '广告还没准备好，请几分钟后再试。';

  @override
  String get pickBusToCrane => '点击停车场里的巴士将它吊起';

  @override
  String get cancel => '取消';

  @override
  String get shopTitle => '商店';

  @override
  String get shopTabDeals => '特惠';

  @override
  String get shopTabBoosters => '道具';

  @override
  String get shopTabBuses => '巴士';

  @override
  String get shopTabPassengers => '乘客';

  @override
  String get shopNotAvailableHere => '此设备无法使用商店。';

  @override
  String get shopBoosterPack => '道具包';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '每种道具 $boosters 个 + $coins 金币';
  }

  @override
  String get shopRemoveAds => '高级版';

  @override
  String get shopRemoveAdsDetail => '关卡之间无广告 + 1 个 VIP 车位';

  @override
  String get shopOwned => '已购买';

  @override
  String get shopActive => '已激活';

  @override
  String get shopAdPrivacy => '广告隐私';

  @override
  String get shopThanks => '感谢你的支持！';

  @override
  String get shopPending => '付款处理中，完成后会自动到账。';

  @override
  String get shopFailed => '购买未成功，请稍后再试。';

  @override
  String get shopNotReady => '商店还没准备好。';

  @override
  String get shopComingSoon => '即将推出';

  @override
  String get shopComingSoonNote => '部分商品尚未开售,请稍后再来!';

  @override
  String get shopBack => '返回';

  @override
  String shopItemSingle(int count, String booster) {
    return '$booster x$count';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return '组合 $booster x$count';
  }

  @override
  String get shopWeeklyTitle => '每周特惠';

  @override
  String get winTitle => '过关！';

  @override
  String get winSubtitle => '乘客都已出发。';

  @override
  String get winDoubleCoins => '金币翻倍';

  @override
  String get winNext => '下一关';

  @override
  String get jamTitle => '堵车了！';

  @override
  String get jamBody => '车站已满，没有巴士能接走路边的乘客。\n复活：车站多 1 个车位。';

  @override
  String jamStationMax(int bays) {
    return '车站已有 $bays 个车位。';
  }

  @override
  String get jamRevive => '复活';

  @override
  String get jamOrUseBooster => '或使用下方的道具';

  @override
  String get jamRestart => '再玩一次';

  @override
  String get restartTitle => '再玩一次本关？';

  @override
  String get restartBody => '本关将从头开始。用掉的道具和金币不会退还。';

  @override
  String unlockTitle(String name) {
    return '新道具：$name';
  }

  @override
  String get unlockHoldHint => '长按道具按钮可再次查看说明。';

  @override
  String unlockGift(int count) {
    return '赠送 $count 次免费使用。';
  }

  @override
  String get unlockPlay => '开始';

  @override
  String get gameFull => '满员！';

  @override
  String gameCombo(int count) {
    return '连击 x$count！';
  }

  @override
  String get gameRoadFull => '道路满了！';

  @override
  String get gameStationFull => '车站满了！';

  @override
  String homePlay(int level) {
    return '开始 · 第 $level 关';
  }

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsSound => '音效';

  @override
  String get settingsSoundOff => '关闭音效';

  @override
  String get settingsSoundOn => '开启音效';

  @override
  String get settingsMusic => '背景音乐';

  @override
  String get settingsMusicOff => '关闭音乐';

  @override
  String get settingsMusicOn => '开启音乐';

  @override
  String get settingsDone => '完成';

  @override
  String get settingsLanguage => '语言';

  @override
  String get languageSystem => '跟随手机';

  @override
  String get hudHome => '主页';

  @override
  String get premiumTitle => '高级版';

  @override
  String get premiumBody => '一次购买，永久拥有。';

  @override
  String get premiumBenefitsLink => '包含什么？';

  @override
  String get premiumBenefitVip => 'VIP 车位：每关多 1 个车位';

  @override
  String get premiumBenefitNoAds => '关卡之间无广告';

  @override
  String get premiumBenefitRewarded => '奖励广告只在你想看时播放';

  @override
  String premiumBenefitCoins(int coins) {
    return '立即获得 $coins 金币';
  }

  @override
  String get boosterHelpTitle => '道具';

  @override
  String get boosterHelpOk => '知道了';

  @override
  String get dailyTitle => '每日奖励';

  @override
  String get dailySubtitle => '每天一份礼物，第7天最丰厚。漏掉一天就从第1天重新开始。';

  @override
  String dailyDay(int day) {
    return '第$day天';
  }

  @override
  String get dailyClaim => '领取';

  @override
  String get dailyDouble => '双倍领取';

  @override
  String get dailyComeBack => '明天再来领取下一份礼物。';

  @override
  String get updateReadyTitle => '新版本！';

  @override
  String get updateReadyBody => '新版本已下载完成。';

  @override
  String get updateReadyNote => '重启游戏即可安装，进度会保留。';

  @override
  String get updateRestart => '重启';

  @override
  String get updateLater => '稍后';

  @override
  String get settingsBusEffects => '巴士特效';

  @override
  String get settingsScenery => '场景';

  @override
  String get sceneryAuto => '自动';

  @override
  String get sceneryTime => '时段';

  @override
  String get sceneryWeather => '天气';

  @override
  String get sceneryDay => '白天';

  @override
  String get sceneryDusk => '黄昏';

  @override
  String get sceneryNight => '夜晚';

  @override
  String get sceneryClear => '晴';

  @override
  String get scenerySnow => '雪';

  @override
  String get sceneryAutoHint => '自动：跟随手机时间，天气每隔几小时变化。';

  @override
  String get challengeTitle => '每日挑战';

  @override
  String challengeHud(String date) {
    return '挑战 $date';
  }

  @override
  String challengePlay(int day) {
    return '开始 · $day日';
  }

  @override
  String get challengeDone => '挑战已完成';

  @override
  String get challengeToday => '今天';

  @override
  String get challengeLegendDone => '已完成';

  @override
  String get challengeLegendMissed => '错过，可补玩';

  @override
  String get challengeLegendLocked => '未到';

  @override
  String get challengeHint => '补玩本月错过的日子，集满星星赢取金杯！';

  @override
  String get challengeBack => '日历';

  @override
  String get cupsTitle => '奖杯收藏';

  @override
  String get cupGold => '金';

  @override
  String get cupSilver => '银';

  @override
  String get cupBronze => '铜';

  @override
  String get cupsPlaying => '进行中';

  @override
  String get cupsFull => '每天都有星！';

  @override
  String get mechanicNew => '新玩法';

  @override
  String get hiddenBusTitle => '神秘巴士';

  @override
  String get hiddenBusHelp => '带 ? 的灰色巴士隐藏了颜色。';

  @override
  String get hiddenBusHint => '清空它前方的道路，它就会显示颜色，然后像其他巴士一样点击。';

  @override
  String get lockedBusTitle => '上锁巴士';

  @override
  String get lockedBusHelp => '被锁链锁住的巴士不能开走。';

  @override
  String get lockedBusHint => '有一位乘客头顶举着钥匙。他上车后，钥匙就会打开锁。';

  @override
  String get jamLockedBody => '能开出的巴士都上了锁，也没有乘客能上车送钥匙。\n用吊车吊起一辆上锁巴士，或者再玩一次。';

  @override
  String get barrierTitle => '道闸';

  @override
  String get barrierHelp => '红白道闸会拦住它后面的所有巴士。';

  @override
  String get barrierHint => '有一位乘客头顶举着卡片。他上车后，卡片就会打开同色的道闸。';

  @override
  String get jamBarredBody => '能开出的巴士都被道闸拦住，也没有乘客能上车送卡片。\n用吊车吊起一辆巴士，或者再玩一次。';

  @override
  String get skinCity => '城市';

  @override
  String get skinRocket => '火箭';

  @override
  String get skinRaceCar => '赛车';

  @override
  String get shopSkinWorn => '使用中';

  @override
  String get shopSkinWear => '使用';

  @override
  String get shopSkinOwned => '已拥有';

  @override
  String get skinClassic => '经典';

  @override
  String get skinAstronaut => '宇航员';

  @override
  String get skinRacer => '赛车手';

  @override
  String challengeLocked(int level) {
    return '每日挑战在第 $level 关开启';
  }
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return '第 $level 關';
  }

  @override
  String get boosterCrane => '吊車';

  @override
  String get boosterRecolor => '換色';

  @override
  String get boosterCraneHelp => '選擇停車場裡的任意一輛巴士，直接吊到車站。需要一個空車位。';

  @override
  String get boosterRecolorHelp => '交換停車場裡巴士的顏色（只在長度相同的巴士之間）。';

  @override
  String get boosterNeedFreeBay => '需要一個空車位才能使用吊車。';

  @override
  String get boosterNeedTwoBuses => '停車場裡至少要有 2 輛巴士。';

  @override
  String get notEnoughCoins => '金幣不足。';

  @override
  String get adNotReady => '廣告還沒準備好，請幾分鐘後再試。';

  @override
  String get pickBusToCrane => '點擊停車場裡的巴士將它吊起';

  @override
  String get cancel => '取消';

  @override
  String get shopTitle => '商店';

  @override
  String get shopTabDeals => '特惠';

  @override
  String get shopTabBoosters => '道具';

  @override
  String get shopTabBuses => '巴士';

  @override
  String get shopTabPassengers => '乘客';

  @override
  String get shopNotAvailableHere => '此裝置無法使用商店。';

  @override
  String get shopBoosterPack => '道具包';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '每種道具 $boosters 個 + $coins 金幣';
  }

  @override
  String get shopRemoveAds => '高級版';

  @override
  String get shopRemoveAdsDetail => '關卡之間無廣告 + 1 個 VIP 車位';

  @override
  String get shopOwned => '已購買';

  @override
  String get shopActive => '已啟用';

  @override
  String get shopAdPrivacy => '廣告隱私';

  @override
  String get shopThanks => '感謝你的支持！';

  @override
  String get shopPending => '付款處理中，完成後會自動到帳。';

  @override
  String get shopFailed => '購買未成功，請稍後再試。';

  @override
  String get shopNotReady => '商店還沒準備好。';

  @override
  String get shopComingSoon => '即將推出';

  @override
  String get shopComingSoonNote => '部分商品尚未開賣,請稍後再來!';

  @override
  String get shopBack => '返回';

  @override
  String shopItemSingle(int count, String booster) {
    return '$booster x$count';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return '組合 $booster x$count';
  }

  @override
  String get shopWeeklyTitle => '每週特惠';

  @override
  String get winTitle => '過關！';

  @override
  String get winSubtitle => '乘客都已出發。';

  @override
  String get winDoubleCoins => '金幣翻倍';

  @override
  String get winNext => '下一關';

  @override
  String get jamTitle => '塞車了！';

  @override
  String get jamBody => '車站已滿，沒有巴士能接走路邊的乘客。\n復活：車站多 1 個車位。';

  @override
  String jamStationMax(int bays) {
    return '車站已有 $bays 個車位。';
  }

  @override
  String get jamRevive => '復活';

  @override
  String get jamOrUseBooster => '或使用下方的道具';

  @override
  String get jamRestart => '再玩一次';

  @override
  String get restartTitle => '再玩一次本關？';

  @override
  String get restartBody => '本關將從頭開始。用掉的道具和金幣不會退還。';

  @override
  String unlockTitle(String name) {
    return '新道具：$name';
  }

  @override
  String get unlockHoldHint => '長按道具按鈕可再次查看說明。';

  @override
  String unlockGift(int count) {
    return '贈送 $count 次免費使用。';
  }

  @override
  String get unlockPlay => '開始';

  @override
  String get gameFull => '滿員！';

  @override
  String gameCombo(int count) {
    return '連擊 x$count！';
  }

  @override
  String get gameRoadFull => '道路滿了！';

  @override
  String get gameStationFull => '車站滿了！';

  @override
  String homePlay(int level) {
    return '開始 · 第 $level 關';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSound => '音效';

  @override
  String get settingsSoundOff => '關閉音效';

  @override
  String get settingsSoundOn => '開啟音效';

  @override
  String get settingsMusic => '背景音樂';

  @override
  String get settingsMusicOff => '關閉音樂';

  @override
  String get settingsMusicOn => '開啟音樂';

  @override
  String get settingsDone => '完成';

  @override
  String get settingsLanguage => '語言';

  @override
  String get languageSystem => '跟隨手機';

  @override
  String get hudHome => '主頁';

  @override
  String get premiumTitle => '高級版';

  @override
  String get premiumBody => '一次購買，永久擁有。';

  @override
  String get premiumBenefitsLink => '包含什麼？';

  @override
  String get premiumBenefitVip => 'VIP 車位：每關多 1 個車位';

  @override
  String get premiumBenefitNoAds => '關卡之間無廣告';

  @override
  String get premiumBenefitRewarded => '獎勵廣告只在你想看時播放';

  @override
  String premiumBenefitCoins(int coins) {
    return '立即獲得 $coins 金幣';
  }

  @override
  String get boosterHelpTitle => '道具';

  @override
  String get boosterHelpOk => '知道了';

  @override
  String get dailyTitle => '每日獎勵';

  @override
  String get dailySubtitle => '每天一份禮物，第7天最豐厚。漏掉一天就從第1天重新開始。';

  @override
  String dailyDay(int day) {
    return '第$day天';
  }

  @override
  String get dailyClaim => '領取';

  @override
  String get dailyDouble => '雙倍領取';

  @override
  String get dailyComeBack => '明天再來領取下一份禮物。';

  @override
  String get updateReadyTitle => '新版本！';

  @override
  String get updateReadyBody => '新版本已下載完成。';

  @override
  String get updateReadyNote => '重新啟動遊戲即可安裝，進度會保留。';

  @override
  String get updateRestart => '重新啟動';

  @override
  String get updateLater => '稍後';

  @override
  String get settingsBusEffects => '巴士特效';

  @override
  String get settingsScenery => '場景';

  @override
  String get sceneryAuto => '自動';

  @override
  String get sceneryTime => '時段';

  @override
  String get sceneryWeather => '天氣';

  @override
  String get sceneryDay => '白天';

  @override
  String get sceneryDusk => '黃昏';

  @override
  String get sceneryNight => '夜晚';

  @override
  String get sceneryClear => '晴';

  @override
  String get scenerySnow => '雪';

  @override
  String get sceneryAutoHint => '自動：跟隨手機時間，天氣每隔幾小時變化。';

  @override
  String get challengeTitle => '每日挑戰';

  @override
  String challengeHud(String date) {
    return '挑戰 $date';
  }

  @override
  String challengePlay(int day) {
    return '開始 · $day日';
  }

  @override
  String get challengeDone => '挑戰已完成';

  @override
  String get challengeToday => '今天';

  @override
  String get challengeLegendDone => '已完成';

  @override
  String get challengeLegendMissed => '錯過，可補玩';

  @override
  String get challengeLegendLocked => '未到';

  @override
  String get challengeHint => '補玩本月錯過的日子，集滿星星贏取金盃！';

  @override
  String get challengeBack => '日曆';

  @override
  String get cupsTitle => '獎盃收藏';

  @override
  String get cupGold => '金';

  @override
  String get cupSilver => '銀';

  @override
  String get cupBronze => '銅';

  @override
  String get cupsPlaying => '進行中';

  @override
  String get cupsFull => '每天都有星！';

  @override
  String get mechanicNew => '新玩法';

  @override
  String get hiddenBusTitle => '神秘巴士';

  @override
  String get hiddenBusHelp => '帶 ? 的灰色巴士隱藏了顏色。';

  @override
  String get hiddenBusHint => '清空它前方的道路，它就會顯示顏色，然後像其他巴士一樣點擊。';

  @override
  String get lockedBusTitle => '上鎖巴士';

  @override
  String get lockedBusHelp => '被鎖鏈鎖住的巴士不能開走。';

  @override
  String get lockedBusHint => '有一位乘客頭頂舉著鑰匙。他上車後，鑰匙就會打開鎖。';

  @override
  String get jamLockedBody => '能開出的巴士都上了鎖，也沒有乘客能上車送鑰匙。\n用吊車吊起一輛上鎖巴士，或者再玩一次。';

  @override
  String get barrierTitle => '柵欄';

  @override
  String get barrierHelp => '紅白柵欄會擋住它後面的所有巴士。';

  @override
  String get barrierHint => '有一位乘客頭頂舉著卡片。他上車後，卡片就會打開同色的柵欄。';

  @override
  String get jamBarredBody => '能開出的巴士都被柵欄擋住，也沒有乘客能上車送卡片。\n用吊車吊起一輛巴士，或者再玩一次。';

  @override
  String get skinCity => '城市';

  @override
  String get skinRocket => '火箭';

  @override
  String get skinRaceCar => '賽車';

  @override
  String get shopSkinWorn => '使用中';

  @override
  String get shopSkinWear => '使用';

  @override
  String get shopSkinOwned => '已擁有';

  @override
  String get skinClassic => '經典';

  @override
  String get skinAstronaut => '太空人';

  @override
  String get skinRacer => '賽車手';

  @override
  String challengeLocked(int level) {
    return '每日挑戰在第 $level 關開啟';
  }
}
