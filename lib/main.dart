import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'ads/no_rewarded_ads.dart';
import 'ads/rewarded_ads.dart';
import 'audio/audio_players_sound_engine.dart';
import 'audio/game_sound_engine.dart';
import 'data/game_store.dart';
import 'data/hive_game_store.dart';
import 'screens/play/play_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Hive.initFlutter();
  final store = await HiveGameStore.open();
  runApp(
    BusLoopApp(
      store: store,
      ads: const NoRewardedAds(),
      sound: AudioPlayersSoundEngine()..warmUp(),
    ),
  );
}

/// Root widget of Pixel Bus Loop.
class BusLoopApp extends StatelessWidget {
  const BusLoopApp({
    super.key,
    required this.store,
    required this.ads,
    this.sound,
  });

  final GameStore store;
  final RewardedAds ads;

  /// Plays the sounds; `null` (tests) is silent.
  final GameSoundEngine? sound;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixel Bus Loop',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFF2A900),
        fontFamily: 'Nunito',
      ),
      home: PlayScreen(store: store, ads: ads, sound: sound),
    );
  }
}
