import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'music_engine.dart';

/// Where the music plays: like the sound effects (see `gameAudioContext`),
/// the media stream on Android and the ambient category on iOS, mixing
/// with the player's own music, without audio focus.
final musicAudioContext = AudioContext(
  android: const AudioContextAndroid(
    contentType: AndroidContentType.music,
    usageType: AndroidUsageType.game,
    audioFocus: AndroidAudioFocus.none,
  ),
  iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
);

/// Plays the background music loop (`assets/music/`, made by
/// `tools/generate_music.py`) with one looping `audioplayers` player.
/// Ogg Vorbis loops without a gap on Android.
class AudioPlayersMusicEngine implements MusicEngine {
  static const assetPath = 'music/terminal_breeze.ogg';

  /// The fade in, in steps of [_fadeStep].
  static const _fadeSteps = 15;
  static const _fadeStep = Duration(milliseconds: 100);

  Future<AudioPlayer?>? _player;
  Future<void> _last = Future.value();
  double _gain = 0;
  bool _playing = false;

  Future<AudioPlayer?> _load() async {
    try {
      final player = AudioPlayer();
      await player.setAudioContext(musicAudioContext);
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setSource(AssetSource(assetPath));
      return player;
    } catch (_) {
      // This device cannot play it: the game stays silent.
      return null;
    }
  }

  /// Runs [action] after the previous ones, on the loaded player.
  void _then(Future<void> Function(AudioPlayer player) action) {
    final player = _player ??= _load();
    _last = _last.then((_) async {
      try {
        final loaded = await player;
        if (loaded != null) await action(loaded);
      } catch (_) {}
    });
  }

  @override
  void play(double gain) {
    _gain = gain;
    if (_playing) return setGain(gain);
    _playing = true;
    _then((player) async {
      if (!_playing) return;
      await player.setVolume(0);
      await player.resume();
      unawaited(_fadeIn(player));
    });
  }

  Future<void> _fadeIn(AudioPlayer player) async {
    for (var i = 1; i <= _fadeSteps; i++) {
      await Future<void>.delayed(_fadeStep);
      if (!_playing) return;
      try {
        await player.setVolume(_gain * i / _fadeSteps);
      } catch (_) {
        return;
      }
    }
  }

  @override
  void setGain(double gain) {
    _gain = gain;
    _then((player) async {
      if (_playing) await player.setVolume(gain);
    });
  }

  @override
  void pause() {
    _playing = false;
    _then((player) => player.pause());
  }

  @override
  void dispose() {
    _playing = false;
    _then((player) => player.dispose());
  }
}
