// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Pixel Bus Loop';

  @override
  String hudLevel(int level) {
    return 'Уровень $level';
  }

  @override
  String hudPassengersLeft(int left, int total) {
    return 'Пассажиров: $left / $total';
  }

  @override
  String get hudSoundOff => 'Выключить звук';

  @override
  String get hudSoundOn => 'Включить звук';

  @override
  String get hudRestart => 'Заново';

  @override
  String get boosterCrane => 'Кран';

  @override
  String get boosterExtraBay => '+1 место';

  @override
  String get boosterRecolor => 'Смена цветов';

  @override
  String get boosterCraneHelp =>
      'Выберите любой автобус на парковке и перенесите его прямо на остановку. Нужно свободное место.';

  @override
  String get boosterExtraBayHelp =>
      'На остановке на 1 место больше до конца уровня. Один раз за уровень.';

  @override
  String get boosterRecolorHelp =>
      'Меняет цвета автобусов на парковке между собой (только у автобусов одной длины).';

  @override
  String get boosterNeedFreeBay => 'Для крана нужно свободное место.';

  @override
  String get boosterExtraBayUsed =>
      '+1 место можно использовать только раз за уровень.';

  @override
  String get boosterStationMax => 'На остановке уже все места.';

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
  String get shopRemoveAds => 'Убрать рекламу';

  @override
  String get shopRemoveAdsDetail => 'Без рекламы между уровнями';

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
  String get gameStationFull => 'Остановка заполнена!';

  @override
  String homePlay(int level) {
    return 'Играть · Уровень $level';
  }

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsSound => 'Звук';

  @override
  String get settingsHaptics => 'Вибрация';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get languageSystem => 'Язык телефона';

  @override
  String get hudHome => 'Главная';
}
