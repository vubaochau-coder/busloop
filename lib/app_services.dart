import 'ads/ad_service.dart';
import 'ads/no_ad_service.dart';
import 'analytics/game_analytics.dart';
import 'analytics/no_analytics_sink.dart';
import 'audio/game_sound_engine.dart';
import 'data/game_store.dart';
import 'economy/bus_skin.dart';
import 'economy/daily_challenges.dart';
import 'economy/economy_config.dart';
import 'economy/passenger_skin.dart';
import 'economy/skin_shop.dart';
import 'economy/wallet.dart';
import 'premium/shop_cubit.dart';
import 'settings/settings_cubit.dart';
import 'update/app_update_cubit.dart';

/// Everything the screens need from outside the game, built in `main()`.
/// Tests pass only what they use; the rest is "none" (no ads, no shop, no
/// analytics, no sound, default economy).
class AppServices {
  AppServices({
    required this.store,
    AdService? ads,
    this.shop,
    this.analytics = const GameAnalytics(NoAnalyticsSink()),
    this.economy = const EconomyConfig(),
    this.sound,
    this.update,
    this.clock = DateTime.now,
  }) : ads = ads ?? NoAdService(),
       settings = SettingsCubit(store),
       wallet = Wallet(store);

  final GameStore store;

  /// The player's coins and boosters: every change goes through it.
  final Wallet wallet;

  /// Sound, music and language; `main()` loads the saved ones.
  final SettingsCubit settings;
  final AdService ads;

  /// The Play Store products; `null` when there is no store (tests).
  final ShopCubit? shop;
  final GameAnalytics analytics;
  final EconomyConfig economy;

  /// Plays the sounds; `null` is silent.
  final GameSoundEngine? sound;

  /// Google Play's in-app update; `null` when there is none (tests).
  final AppUpdateCubit? update;

  /// The phone's clock (tests set their own).
  final DateTime Function() clock;

  /// The daily challenge (roadmap 9).
  late final DailyChallenges challenges = DailyChallenges(
    store: store,
    wallet: wallet,
    economy: economy,
    clock: clock,
  );

  /// The bus and passenger skins of the shop (roadmap 10).
  late final SkinShop skins = SkinShop(wallet: wallet, economy: economy);

  /// The skin buses are drawn with: the one picked, if owned.
  BusSkin get busSkin =>
      SkinShop.worn(wallet.inventory, settings.state.busSkin);

  /// The skin passengers are drawn in: the one picked, if owned.
  PassengerSkin get passengerSkin =>
      SkinShop.passengerWorn(wallet.inventory, settings.state.passengerSkin);
}
