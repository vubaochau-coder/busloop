import 'package:busloop/audio/game_sound.dart';
import 'package:busloop/audio/game_sound_engine.dart';
import 'package:busloop/data/settings.dart';
import 'package:busloop/game/lot_cue.dart';
import 'package:busloop/screens/play/play_feedback.dart';
import 'package:flutter_test/flutter_test.dart';

class _Engine implements GameSoundEngine {
  final played = <GameSound>[];

  @override
  void play(GameSound sound, {double gain = 1}) => played.add(sound);

  @override
  void dispose() {}
}

void main() {
  test('a passenger boarding pops', () {
    final engine = _Engine();
    PlayFeedback(
      settings: () => const Settings(),
      engine: engine,
    ).cue(LotCue.board);
    expect(engine.played, [GameSound.board0]);
  });

  test('a landing coin dings; nothing plays with sound off', () {
    final engine = _Engine();
    PlayFeedback(settings: () => const Settings(), engine: engine).coinLanded();
    PlayFeedback(
      settings: () => const Settings(sound: false),
      engine: engine,
    ).coinLanded();
    expect(engine.played, [GameSound.coin]);
  });
}
