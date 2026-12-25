// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'レベル $level';
  }

  @override
  String get boosterCrane => 'クレーン';

  @override
  String get boosterRecolor => '色シャッフル';

  @override
  String get boosterCraneHelp => '駐車場の好きなバスを選んで、停留所まで直接運びます。空いた駐車枠が必要です。';

  @override
  String get boosterRecolorHelp => '駐車場のバスの色を入れ替えます（同じ長さのバス同士のみ）。';

  @override
  String get boosterNeedFreeBay => 'クレーンを使うには空いた駐車枠が必要です。';

  @override
  String get boosterNeedTwoBuses => '駐車場にバスが2台以上必要です。';

  @override
  String get notEnoughCoins => 'コインが足りません。';

  @override
  String get adNotReady => '広告の準備ができていません。数分後にもう一度お試しください。';

  @override
  String get pickBusToCrane => '運ぶバスを駐車場からタップ';

  @override
  String get cancel => 'キャンセル';

  @override
  String get shopTitle => 'ショップ';

  @override
  String get shopTabDeals => 'お得';

  @override
  String get shopTabBoosters => 'ブースター';

  @override
  String get shopTabBuses => 'バス';

  @override
  String get shopTabPassengers => '乗客';

  @override
  String get shopNotAvailableHere => 'この端末ではショップを利用できません。';

  @override
  String get shopBoosterPack => 'ブースターパック';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '各ブースター$boosters個 + $coinsコイン';
  }

  @override
  String get shopRemoveAds => 'プレミアム';

  @override
  String get shopRemoveAdsDetail => 'レベル間の広告なし + VIP乗り場1つ';

  @override
  String get shopOwned => '購入済み';

  @override
  String get shopActive => '有効';

  @override
  String get shopAdPrivacy => '広告のプライバシー';

  @override
  String get shopThanks => 'ご支援ありがとうございます！';

  @override
  String get shopPending => '支払い待ちです。完了すると自動で受け取れます。';

  @override
  String get shopFailed => '購入できませんでした。後でもう一度お試しください。';

  @override
  String get shopNotReady => 'ショップの準備ができていません。';

  @override
  String get shopComingSoon => '近日登場';

  @override
  String get shopComingSoonNote => 'まだ販売していない商品があります。また後で見てね!';

  @override
  String get shopBack => '戻る';

  @override
  String shopItemSingle(int count, String booster) {
    return '$booster x$count';
  }

  @override
  String shopItemCombo(int count, String booster) {
    return 'まとめ買い $booster x$count';
  }

  @override
  String get shopWeeklyTitle => '今週のお得';

  @override
  String get winTitle => 'クリア！';

  @override
  String get winSubtitle => '乗客は全員出発しました。';

  @override
  String get winDoubleCoins => 'コイン2倍';

  @override
  String get winNext => '次のレベル';

  @override
  String get jamTitle => '渋滞！';

  @override
  String get jamBody => '停留所が満車で、縁石の乗客を乗せられるバスがありません。\n復活：停留所の駐車枠が1つ増えます。';

  @override
  String jamStationMax(int bays) {
    return '停留所の駐車枠はすでに$baysつです。';
  }

  @override
  String get jamRevive => '復活';

  @override
  String get jamOrUseBooster => 'または下のブースターを使う';

  @override
  String get jamRestart => 'もう一度';

  @override
  String get restartTitle => 'このレベルをもう一度？';

  @override
  String get restartBody => 'レベルは最初からになります。使ったブースターとコインは戻りません。';

  @override
  String unlockTitle(String name) {
    return '新しいブースター：$name';
  }

  @override
  String get unlockHoldHint => 'ブースターを長押しすると、もう一度読めます。';

  @override
  String unlockGift(int count) {
    return '$count回分をプレゼント。';
  }

  @override
  String get unlockPlay => 'プレイ';

  @override
  String get gameFull => '満員！';

  @override
  String gameCombo(int count) {
    return 'コンボ x$count！';
  }

  @override
  String get gameRoadFull => '道路が満車！';

  @override
  String get gameStationFull => '停留所が満車！';

  @override
  String homePlay(int level) {
    return 'プレイ · レベル $level';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSound => '効果音';

  @override
  String get settingsSoundOff => '効果音をオフ';

  @override
  String get settingsSoundOn => '効果音をオン';

  @override
  String get settingsMusic => 'BGM';

  @override
  String get settingsMusicOff => 'BGMをオフ';

  @override
  String get settingsMusicOn => 'BGMをオン';

  @override
  String get settingsDone => '完了';

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageSystem => '端末の言語';

  @override
  String get hudHome => 'ホーム';

  @override
  String get premiumTitle => 'プレミアム';

  @override
  String get premiumBody => '一度の購入でずっと使えます。';

  @override
  String get premiumBenefitsLink => '内容を見る';

  @override
  String get premiumBenefitVip => 'VIP乗り場：すべてのレベルで乗り場が1つ増える';

  @override
  String get premiumBenefitNoAds => 'レベル間の広告なし';

  @override
  String get premiumBenefitRewarded => 'ボーナス広告は見たいときだけ';

  @override
  String premiumBenefitCoins(int coins) {
    return '今すぐ$coinsコインもらえる';
  }

  @override
  String get boosterHelpTitle => 'ブースター';

  @override
  String get boosterHelpOk => 'OK';

  @override
  String get dailyTitle => 'デイリーボーナス';

  @override
  String get dailySubtitle => '毎日プレゼント、7日目が一番豪華。1日休むと1日目からやり直し。';

  @override
  String dailyDay(int day) {
    return '$day日目';
  }

  @override
  String get dailyClaim => '受け取る';

  @override
  String get dailyDouble => '2倍で受け取る';

  @override
  String get dailyComeBack => '次のプレゼントはまた明日。';

  @override
  String get updateReadyTitle => '新しいバージョン！';

  @override
  String get updateReadyBody => '新しいバージョンをダウンロードしました。';

  @override
  String get updateReadyNote => 'ゲームを再起動するとインストールされます。進行状況はそのまま残ります。';

  @override
  String get updateRestart => '再起動';

  @override
  String get updateLater => 'あとで';

  @override
  String get settingsBusEffects => 'バスのエフェクト';

  @override
  String get settingsScenery => '景色';

  @override
  String get sceneryAuto => '自動';

  @override
  String get sceneryTime => '時間帯';

  @override
  String get sceneryWeather => '天気';

  @override
  String get sceneryDay => '昼';

  @override
  String get sceneryDusk => '夕方';

  @override
  String get sceneryNight => '夜';

  @override
  String get sceneryClear => '晴れ';

  @override
  String get scenerySnow => '雪';

  @override
  String get sceneryAutoHint => '自動：端末の時刻に合わせ、天気は数時間ごとに変わります。';

  @override
  String get challengeTitle => 'デイリーチャレンジ';

  @override
  String challengeHud(String date) {
    return 'チャレンジ $date';
  }

  @override
  String challengePlay(int day) {
    return 'プレイ · $day日';
  }

  @override
  String get challengeDone => 'チャレンジ達成';

  @override
  String get challengeToday => '今日';

  @override
  String get challengeLegendDone => 'クリア';

  @override
  String get challengeLegendMissed => '未プレイ・あとで遊べる';

  @override
  String get challengeLegendLocked => 'まだ';

  @override
  String get challengeHint => '今月の未プレイ日を遊んで星を集め、金のトロフィーを手に入れよう！';

  @override
  String get challengeBack => 'カレンダー';

  @override
  String get cupsTitle => 'トロフィーコレクション';

  @override
  String get cupGold => '金';

  @override
  String get cupSilver => '銀';

  @override
  String get cupBronze => '銅';

  @override
  String get cupsPlaying => '挑戦中';

  @override
  String get cupsFull => '毎日星を獲得！';

  @override
  String get mechanicNew => '新しいしくみ';

  @override
  String get hiddenBusTitle => 'ミステリーバス';

  @override
  String get hiddenBusHelp => '? のついた灰色のバスは色が分かりません。';

  @override
  String get hiddenBusHint => '前の道をあけると色が分かります。あとは他のバスと同じようにタップします。';

  @override
  String get lockedBusTitle => 'ロックバス';

  @override
  String get lockedBusHelp => '鎖でロックされたバスは動けません。';

  @override
  String get lockedBusHint => '乗客の一人が頭の上にカギを持っています。その乗客がバスに乗ると、カギがロックを開けます。';

  @override
  String get jamLockedBody =>
      '出られるバスはすべてロック中で、カギを届けるために乗れる乗客もいません。\nクレーンでロックバスを持ち上げるか、もう一度プレイしましょう。';

  @override
  String get barrierTitle => 'ゲート';

  @override
  String get barrierHelp => '赤白のゲートは、その先へ行くバスをすべて止めます。';

  @override
  String get barrierHint =>
      '乗客の一人が頭の上にカードを持っています。その乗客がバスに乗ると、カードが同じ色のゲートを開けます。';

  @override
  String get jamBarredBody =>
      '出られるバスはすべてゲートに止められていて、カードを届けるために乗れる乗客もいません。\nクレーンでバスを持ち上げるか、もう一度プレイしましょう。';

  @override
  String get skinCity => 'シティ';

  @override
  String get skinRocket => 'ロケット';

  @override
  String get skinRaceCar => 'レーシングカー';

  @override
  String get shopSkinWorn => '使用中';

  @override
  String get shopSkinWear => '使う';

  @override
  String get shopSkinOwned => '入手済み';

  @override
  String get skinClassic => 'クラシック';

  @override
  String get skinAstronaut => '宇宙飛行士';

  @override
  String get skinRacer => 'レーサー';

  @override
  String challengeLocked(int level) {
    return 'デイリーチャレンジはレベル$levelで解放';
  }
}
