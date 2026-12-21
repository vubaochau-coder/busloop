// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Pixel Bus Loop';

  @override
  String hudLevel(int level) {
    return 'レベル $level';
  }

  @override
  String hudPassengersLeft(int left, int total) {
    return '残りの乗客 $left / $total';
  }

  @override
  String get hudSoundOff => '音を消す';

  @override
  String get hudSoundOn => '音を出す';

  @override
  String get hudRestart => 'やり直す';

  @override
  String get boosterCrane => 'クレーン';

  @override
  String get boosterExtraBay => '駐車枠+1';

  @override
  String get boosterRecolor => '色シャッフル';

  @override
  String get boosterCraneHelp => '駐車場の好きなバスを選んで、停留所まで直接運びます。空いた駐車枠が必要です。';

  @override
  String get boosterExtraBayHelp => 'レベルの終わりまで停留所の駐車枠が1つ増えます。1レベルに1回。';

  @override
  String get boosterRecolorHelp => '駐車場のバスの色を入れ替えます（同じ長さのバス同士のみ）。';

  @override
  String get boosterNeedFreeBay => 'クレーンを使うには空いた駐車枠が必要です。';

  @override
  String get boosterExtraBayUsed => '駐車枠+1は1レベルに1回だけ使えます。';

  @override
  String get boosterStationMax => '停留所の駐車枠はすでに最大です。';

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
  String get shopNotAvailableHere => 'この端末ではショップを利用できません。';

  @override
  String get shopBoosterPack => 'ブースターパック';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '各ブースター$boosters個 + $coinsコイン';
  }

  @override
  String get shopRemoveAds => '広告を削除';

  @override
  String get shopRemoveAdsDetail => 'レベル間の広告がなくなります';

  @override
  String get shopOwned => '購入済み';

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
  String unlockTitle(String name) {
    return '新しいブースター：$name';
  }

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
  String get gameStationFull => '停留所が満車！';

  @override
  String homePlay(int level) {
    return 'プレイ · レベル $level';
  }

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSound => 'サウンド';

  @override
  String get settingsHaptics => 'バイブ';

  @override
  String get settingsLanguage => '言語';

  @override
  String get languageSystem => '端末の言語';

  @override
  String get hudHome => 'ホーム';
}
