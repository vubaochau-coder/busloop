// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Rumbus';

  @override
  String hudLevel(int level) {
    return 'Уровень $level';
  }

  @override
  String get boosterCrane => 'Кран';

  @override
  String get boosterRecolor => 'Смена цветов';

  @override
  String get boosterCraneHelp =>
      'Выберите любой автобус на парковке и перенесите его прямо на остановку. Нужно свободное место.';

  @override
  String get boosterRecolorHelp =>
      'Меняет цвета автобусов на парковке между собой (только у автобусов одной длины).';

  @override
  String get boosterNeedFreeBay => 'Для крана нужно свободное место.';

  @override
  String get boosterNeedTwoBuses =>
      'На парковке должно быть хотя бы 2 автобуса.';

  @override
  String get notEnoughCoins => 'Не хватает монет.';

  @override
  String get adNotReady =>
      'Реклама ещё не готова. Попробуйте через несколько минут.';

  @override
  String get pickBusToCrane =>
      'Нажмите на автобус на парковке, чтобы поднять его';

  @override
  String get cancel => 'Отмена';

  @override
  String get shopTitle => 'Магазин';

  @override
  String get shopNotAvailableHere => 'Магазин недоступен на этом устройстве.';

  @override
  String get shopBoosterPack => 'Набор бустеров';

  @override
  String shopBoosterPackDetail(int boosters, int coins) {
    return '$boosters каждого бустера + $coins монет';
  }

  @override
  String get shopRemoveAds => 'Премиум';

  @override
  String get shopRemoveAdsDetail => 'Без рекламы между уровнями + 1 VIP-место';

  @override
  String get shopOwned => 'Куплено';

  @override
  String get shopAdPrivacy => 'Конфиденциальность рекламы';

  @override
  String get shopThanks => 'Спасибо за поддержку!';

  @override
  String get shopPending =>
      'Оплата обрабатывается. Покупка придёт после её завершения.';

  @override
  String get shopFailed => 'Покупка не прошла. Попробуйте позже.';

  @override
  String get shopNotReady => 'Магазин ещё не готов.';

  @override
  String get shopComingSoon => 'Скоро';

  @override
  String get shopComingSoonNote =>
      'Некоторые товары пока не продаются. Загляните позже!';

  @override
  String get shopBack => 'Назад';

  @override
  String get shopCoinSection => 'Потратить монеты';

  @override
  String get shopSingleTitle => 'Бустеры поштучно';

  @override
  String get shopSingleDetail => 'По одному';

  @override
  String get shopComboTitle => 'Наборы';

  @override
  String shopComboDetail(int count, int percent) {
    return '$count одного вида, выгода $percent%';
  }

  @override
  String get shopWeeklyTitle => 'Скидка недели';

  @override
  String shopWeeklyDetail(int percent) {
    return '−$percent%, по одному каждого в неделю';
  }

  @override
  String shopWeeklyWait(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ещё $days дня',
      many: 'Ещё $days дней',
      few: 'Ещё $days дня',
      one: 'Ещё $days день',
    );
    return '$_temp0';
  }

  @override
  String get winTitle => 'Победа!';

  @override
  String get winSubtitle => 'Все пассажиры в пути.';

  @override
  String get winDoubleCoins => 'Удвоить монеты';

  @override
  String get winNext => 'Следующий уровень';

  @override
  String get jamTitle => 'Пробка!';

  @override
  String get jamBody =>
      'Остановка заполнена, и ни один автобус на ней не может забрать пассажиров у бордюра.\nВоскрешение: на остановке на 1 место больше.';

  @override
  String jamStationMax(int bays) {
    return 'На остановке уже $bays мест.';
  }

  @override
  String get jamRevive => 'Воскресить';

  @override
  String get jamOrUseBooster => 'или используйте бустер ниже';

  @override
  String get jamRestart => 'Играть снова';

  @override
  String unlockTitle(String name) {
    return 'Новый бустер: $name';
  }

  @override
  String get unlockHoldHint =>
      'Нажмите и удерживайте бустер, чтобы прочитать это снова.';

  @override
  String unlockGift(int count) {
    return 'В подарок: $count использования.';
  }

  @override
  String get unlockPlay => 'Играть';

  @override
  String get gameFull => 'ПОЛОН!';

  @override
  String gameCombo(int count) {
    return 'КОМБО x$count!';
  }

  @override
  String get gameRoadFull => 'Дорога забита!';

  @override
  String get gameStationFull => 'Остановка заполнена!';

  @override
  String homePlay(int level) {
    return 'Играть · Уровень $level';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsSound => 'Звуковые эффекты';

  @override
  String get settingsSoundOff => 'Выключить эффекты';

  @override
  String get settingsSoundOn => 'Включить эффекты';

  @override
  String get settingsMusic => 'Музыка';

  @override
  String get settingsMusicOff => 'Выключить музыку';

  @override
  String get settingsMusicOn => 'Включить музыку';

  @override
  String get settingsDone => 'Готово';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystem => 'Язык телефона';

  @override
  String get hudHome => 'Главная';

  @override
  String get premiumTitle => 'Премиум';

  @override
  String get premiumBody => 'Покупка один раз — навсегда.';

  @override
  String get premiumBenefitsLink => 'Что входит?';

  @override
  String get premiumBenefitVip =>
      'VIP-место: на одно место больше в каждом уровне';

  @override
  String get premiumBenefitNoAds => 'Без рекламы между уровнями';

  @override
  String get premiumBenefitRewarded => 'Реклама за бонусы — только по желанию';

  @override
  String get boosterHelpTitle => 'Бустеры';

  @override
  String get boosterHelpOk => 'Понятно';

  @override
  String get dailyTitle => 'Ежедневный подарок';

  @override
  String get dailySubtitle =>
      'Подарок каждый день, лучший — на 7-й день. Пропустил день — всё с 1-го дня.';

  @override
  String dailyDay(int day) {
    return 'День $day';
  }

  @override
  String get dailyClaim => 'Забрать';

  @override
  String get dailyDouble => 'Забрать x2';

  @override
  String get dailyComeBack => 'Возвращайся завтра за следующим подарком.';

  @override
  String get updateReadyTitle => 'Новая версия!';

  @override
  String get updateReadyBody => 'Новая версия загружена.';

  @override
  String get updateReadyNote =>
      'Перезапустите игру, чтобы установить её. Прогресс сохранится.';

  @override
  String get updateRestart => 'Перезапустить';

  @override
  String get updateLater => 'Позже';

  @override
  String get settingsScenery => 'Пейзаж';

  @override
  String get sceneryAuto => 'Авто';

  @override
  String get sceneryTime => 'Время суток';

  @override
  String get sceneryWeather => 'Погода';

  @override
  String get sceneryDay => 'День';

  @override
  String get sceneryDusk => 'Закат';

  @override
  String get sceneryNight => 'Ночь';

  @override
  String get sceneryClear => 'Ясно';

  @override
  String get scenerySnow => 'Снег';

  @override
  String get sceneryAutoHint =>
      'Авто — по часам телефона; погода меняется раз в несколько часов.';
}
