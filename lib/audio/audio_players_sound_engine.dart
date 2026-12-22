import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'game_sound_engine.dart';
import 'game_sound.dart';

/// Where game sounds play. Android: the media stream (`USAGE_GAME`), like
/// most games, so the volume keys and media volume control them and silent
/// mode (which only mutes calls and notifications) does not; no audio focus,
/// so the player's music keeps playing. iOS: the ambient category, which
/// mixes with other audio and follows the silent switch, as Apple advises.
final gameAudioContext = AudioContext(
  android: const AudioContextAndroid(
    contentType: AndroidContentType.sonification,
    usageType: AndroidUsageType.game,
    audioFocus: AndroidAudioFocus.none,
  ),
  iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
);

/// Plays with `audioplayers` (copied from the Akari project): a few
/// preloaded players per sound used in turn, low-latency mode on Android.
/// Game sounds mix with the device's music (see [gameAudioContext]).
class AudioPlayersSoundEngine implements GameSoundEngine {
  final _players = <GameSound, List<AudioPlayer>>{};
  final _next = <GameSound, int>{};
  final _gains = <AudioPlayer, double>{};
  Future<void>? _ready;

  static bool get _lowLatency =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _prepare() async {
    try {
      await AudioPlayer.global.setAudioContext(gameAudioContext);
    } catch (_) {}
    for (final sound in GameSound.values) {
      _players[sound] = [
        for (var i = 0; i < sound.voices; i++) ?await _load(sound),
      ];
    }
  }

  Future<AudioPlayer?> _load(GameSound sound) async {
    try {
      final player = AudioPlayer();
      await player.setReleaseMode(ReleaseMode.stop);
      if (_lowLatency) await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setSource(AssetSource(sound.assetPath));
      return player;
    } catch (_) {
      // This device cannot play it: skip it, the game still works.
      return null;
    }
  }

  /// Loads the files in the background so the first sound is not late.
  void warmUp() => _ready ??= _prepare();

  @override
  void play(GameSound sound, {double gain = 1}) {
    warmUp();
    unawaited(_play(sound, gain));
  }

  Future<void> _play(GameSound sound, double gain) async {
    try {
      await _ready;
      final list = _players[sound];
      if (list == null || list.isEmpty) return;
      final i = (_next[sound] ?? 0) % list.length;
      _next[sound] = i + 1;
      final player = list[i];
      await player.stop();
      if (_gains[player] != gain) {
        _gains[player] = gain;
        await player.setVolume(gain);
      }
      await player.resume();
    } catch (_) {}
  }

  @override
  void dispose() {
    for (final list in _players.values) {
      for (final player in list) {
        player.dispose();
      }
    }
    _players.clear();
    _gains.clear();
  }
}
