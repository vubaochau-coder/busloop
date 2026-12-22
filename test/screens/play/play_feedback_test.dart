import 'package:busloop/audio/game_sound.dart';
import 'package:busloop/audio/game_sound_engine.dart';
import 'package:busloop/data/settings.dart';
import 'package:busloop/game/lot_cue.dart';
import 'package:busloop/screens/play/play_feedback.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Engine implements GameSoundEngine {
  final played = <GameSound>[];

  @override
  void play(GameSound sound, {double gain = 1}) => played.add(sound);

  @override
  void dispose() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final vibrations = <Object?>[];

  setUp(() {
    vibrations.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            vibrations.add(call.arguments);
          }
          return null;
        });
  });

  test('a passenger boarding pops and ticks lightly', () {
    final engine = _Engine();
    PlayFeedback(
      settings: () => const Settings(),
      engine: engine,
    ).cue(LotCue.board);
    expect(engine.played, [GameSound.board0]);
    expect(vibrations, ['HapticFeedbackType.selectionClick']);
  });

  test('no tick with vibration off; a landing coin dings and ticks', () {
    final engine = _Engine();
    PlayFeedback(
      settings: () => const Settings(haptics: false),
      engine: engine,
    ).cue(LotCue.board);
    expect(vibrations, isEmpty);
    PlayFeedback(settings: () => const Settings(), engine: engine).coinLanded();
    expect(engine.played.last, GameSound.coin);
    expect(vibrations, ['HapticFeedbackType.selectionClick']);
  });
}
