import 'package:busloop/audio/background_music.dart';
import 'package:busloop/audio/music_engine.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/settings/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingMusicEngine implements MusicEngine {
  final calls = <String>[];

  @override
  void play(double gain) => calls.add('play $gain');

  @override
  void setGain(double gain) => calls.add('gain $gain');

  @override
  void pause() => calls.add('pause');

  @override
  void dispose() => calls.add('dispose');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordingMusicEngine engine;
  late SettingsCubit settings;
  late BackgroundMusic music;
  late ValueNotifier<bool> adShowing;

  setUp(() {
    engine = RecordingMusicEngine();
    settings = SettingsCubit(MemoryGameStore());
    adShowing = ValueNotifier(false);
    music = BackgroundMusic(
      engine: engine,
      settings: settings,
      adShowing: adShowing,
    )..start();
  });

  tearDown(() => music.dispose());

  /// Lets the settings stream deliver.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('the music starts at the default volume', () {
    expect(engine.calls, ['play 0.36']);
  });

  test('the volume and the icon change the music', () async {
    await settings.setMusicVolume(50, save: false);
    await settle();
    await settings.toggleMusic();
    await settle();
    await settings.toggleMusic();
    await settle();
    expect(engine.calls, ['play 0.36', 'gain 0.25', 'pause', 'play 0.25']);
  });

  test('the music pauses in the background and comes back', () {
    music
      ..onLifecycle(AppLifecycleState.inactive)
      ..onLifecycle(AppLifecycleState.hidden)
      ..onLifecycle(AppLifecycleState.paused)
      ..onLifecycle(AppLifecycleState.resumed);
    expect(engine.calls, ['play 0.36', 'pause', 'play 0.36']);
  });

  test('the music pauses while a full-screen ad shows', () {
    // AdMob's ad screen is translucent: the app only turns inactive.
    music.onLifecycle(AppLifecycleState.inactive);
    adShowing.value = true;
    adShowing.value = false;
    expect(engine.calls, ['play 0.36', 'pause', 'play 0.36']);
  });

  test('music turned off stays off when the app comes back', () async {
    await settings.toggleMusic();
    await settle();
    music
      ..onLifecycle(AppLifecycleState.paused)
      ..onLifecycle(AppLifecycleState.resumed);
    expect(engine.calls, ['play 0.36', 'pause']);
  });

  test('sound effects do not touch the music', () async {
    await settings.toggleSound();
    await settle();
    expect(engine.calls, ['play 0.36']);
  });
}
