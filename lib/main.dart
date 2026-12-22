import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'ads/ad_config.dart';
import 'ads/ad_manager.dart';
import 'ads/ad_service.dart';
import 'ads/network/admob/admob_network.dart';
import 'ads/no_ad_service.dart';
import 'analytics/analytics_ad_event_sink.dart';
import 'analytics/analytics_sink.dart';
import 'analytics/firebase_analytics_sink.dart';
import 'analytics/game_analytics.dart';
import 'analytics/no_analytics_sink.dart';
import 'app_services.dart';
import 'audio/audio_players_music_engine.dart';
import 'audio/audio_players_sound_engine.dart';
import 'audio/background_music.dart';
import 'audio/game_sound.dart';
import 'audio/sound_player.dart';
import 'widgets/pixel_click.dart';
import 'data/hive_game_store.dart';
import 'firebase/firebase_boot.dart';
import 'premium/no_purchase_gateway.dart';
import 'premium/play_billing_gateway.dart';
import 'premium/shop_cubit.dart';
import 'remote/default_remote_values.dart';
import 'remote/firebase_remote_values.dart';
import 'remote/remote_economy.dart';
import 'data/settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'screens/home/home_screen.dart';
import 'screens/update/update_listener_widget.dart';
import 'settings/settings_cubit.dart';
import 'update/app_update_cubit.dart';
import 'update/hive_update_snooze_store.dart';
import 'update/play_app_update_gateway.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_locale.dart';
import 'core/l10n_ext.dart';
import 'l10n/app_localizations.dart';

/// Ads, the Play Store and Firebase run on Android only (web has none).
bool get _isAndroid =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final firebase = await FirebaseBoot.start();
  await Hive.initFlutter();
  final store = await HiveGameStore.open();
  final remote = RemoteEconomy(
    (firebase ? await FirebaseRemoteValues.load() : null) ??
        const DefaultRemoteValues(),
  );
  final AnalyticsSink analytics = firebase
      ? FirebaseAnalyticsSink()
      : const NoAnalyticsSink();
  final shop = ShopCubit(
    store: store,
    gateway: _isAndroid ? PlayBillingGateway() : const NoPurchaseGateway(),
  );
  final ads = _adService(shop, remote, analytics);
  final update = _isAndroid
      ? AppUpdateCubit(
          gateway: PlayAppUpdateGateway(),
          snoozes: await HiveUpdateSnoozeStore.open(),
        )
      : null;
  final services = AppServices(
    store: store,
    ads: ads,
    shop: shop,
    analytics: GameAnalytics(analytics),
    economy: remote.economy,
    sound: AudioPlayersSoundEngine()..warmUp(),
    update: update,
  );
  await services.settings.load();
  final clicks = SoundPlayer(
    volume: () => services.settings.state.soundLevel,
    engine: services.sound,
  );
  PixelClick.sound = () => clicks.play(GameSound.click);
  BackgroundMusic(
    engine: AudioPlayersMusicEngine(),
    settings: services.settings,
    adShowing: ads.showingFullScreen,
  ).start();
  runApp(BusLoopApp(services: services));
  // Store prices, consent and the first ad loads come after the first
  // frame (the saved purchases are read first).
  await shop.initialize();
  await ads.initialize();
  // Last: Play may show its own dialog over the home screen.
  await update?.check();
}

/// AdMob on Android: Google's test units in debug builds, the app's units in
/// release ([AdConfig.forBuild]). The "no ads" pack turns interstitials off.
AdService _adService(
  ShopCubit shop,
  RemoteEconomy remote,
  AnalyticsSink analytics,
) {
  if (!_isAndroid) return NoAdService();
  return AdManager(
    network: AdMobNetwork(),
    config: AdConfig.forBuild(interstitial: remote.interstitial),
    events: AnalyticsAdEventSink(analytics),
    entitlements: shop,
  );
}

/// Root widget of Pixel Bus Loop.
class BusLoopApp extends StatelessWidget {
  const BusLoopApp({super.key, required this.services, this.locale});

  final AppServices services;

  /// The UI language, over the one picked in the settings (tests).
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, Settings>(
      bloc: services.settings,
      buildWhen: (before, after) => before.language != after.language,
      builder: (context, settings) =>
          _app(locale ?? appLanguageByTag(settings.language)?.locale),
    );
  }

  /// [locale] `null` follows the phone.
  Widget _app(Locale? locale) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localeListResolutionCallback: resolveAppLocale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFF2A900),
        fontFamily: 'Nunito',
      ),
      navigatorObservers: [UpdateListenerWidget.routeObserver],
      home: _home(),
    );
  }

  Widget _home() {
    final home = HomeScreen(services: services);
    final update = services.update;
    if (update == null) return home;
    return UpdateListenerWidget(update: update, child: home);
  }
}
