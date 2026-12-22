import 'package:busloop/audio/game_sound.dart';
import 'package:busloop/audio/game_sound_engine.dart';
import 'package:busloop/audio/sound_player.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingEngine implements GameSoundEngine {
  final played = <GameSound>[];
  final gains = <double>[];

  @override
  void play(GameSound sound, {double gain = 1}) {
    played.add(sound);
    gains.add(gain);
  }

  @override
  void dispose() {}
}

void main() {
  late RecordingEngine engine;
  late DateTime now;
  var volume = 100;

  SoundPlayer player() =>
      SoundPlayer(volume: () => volume, engine: engine, clock: () => now);

  setUp(() {
    engine = RecordingEngine();
    now = DateTime(2026);
    volume = 100;
  });

  void wait(int ms) => now = now.add(Duration(milliseconds: ms));

  test('boardings close together climb the scale and stop at the top', () {
    final sounds = player();
    for (var i = 0; i < 10; i++) {
      sounds.board();
      wait(90);
    }
    expect(engine.played, [
      ...GameSound.boardSteps,
      GameSound.board7,
      GameSound.board7,
    ]);
  });

  test('a pause starts the combo again', () {
    final sounds = player()..board();
    wait(90);
    sounds.board();
    wait(600);
    sounds.board();
    expect(engine.played, [
      GameSound.board0,
      GameSound.board1,
      GameSound.board0,
    ]);
  });

  test('the same sound is not repeated faster than the minimum gap', () {
    final sounds = player()..play(GameSound.tap);
    wait(10);
    sounds.play(GameSound.tap);
    wait(60);
    sounds.play(GameSound.tap);
    expect(engine.played, [GameSound.tap, GameSound.tap]);
  });

  test('sounds play at the squared volume', () {
    volume = 50;
    player().play(GameSound.win);
    expect(engine.gains, [0.25]);
  });

  test('nothing plays with sound off', () {
    volume = 0;
    player()
      ..play(GameSound.win)
      ..board();
    expect(engine.played, isEmpty);
  });

  test('every sound has a file in assets', () {
    for (final sound in GameSound.values) {
      expect(sound.assetPath, startsWith('sounds/'));
    }
  });
}
