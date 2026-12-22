import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../data/settings.dart';
import '../settings/settings_cubit.dart';
import 'audio_gain.dart';
import 'music_engine.dart';

/// Plays the background music while the app is on screen and the player
/// has it on, at their music volume. It stops when the app goes to the
/// background (home button) or a full-screen ad shows, and comes back
/// with it.
class BackgroundMusic {
  BackgroundMusic({
    required MusicEngine engine,
    required SettingsCubit settings,
    ValueListenable<bool>? adShowing,
  }) : _engine = engine,
       _settings = settings,
       _adShowing = adShowing;

  final MusicEngine _engine;
  final SettingsCubit _settings;

  /// True while a full-screen ad is up (it has its own sound).
  final ValueListenable<bool>? _adShowing;
  StreamSubscription<Settings>? _changes;
  AppLifecycleListener? _lifecycle;
  bool _onScreen = true;
  bool _playing = false;
  double _gain = 0;

  /// Starts following the settings and the app lifecycle.
  void start() {
    _changes = _settings.stream.listen((_) => _sync());
    _lifecycle = AppLifecycleListener(onStateChange: onLifecycle);
    _adShowing?.addListener(_sync);
    _sync();
  }

  /// The app went to the background or came back. `inactive` (a system
  /// dialog, the notification shade) keeps the music going.
  @visibleForTesting
  void onLifecycle(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _onScreen = true;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _onScreen = false;
      case AppLifecycleState.inactive:
        return;
    }
    _sync();
  }

  void _sync() {
    final level = _settings.state.musicLevel;
    final adShowing = _adShowing?.value ?? false;
    if (_onScreen && !adShowing && level > 0) {
      final gain = audioGain(level);
      if (!_playing) {
        _engine.play(gain);
      } else if (gain != _gain) {
        _engine.setGain(gain);
      }
      _playing = true;
      _gain = gain;
    } else if (_playing) {
      _engine.pause();
      _playing = false;
    }
  }

  Future<void> dispose() async {
    await _changes?.cancel();
    _adShowing?.removeListener(_sync);
    _lifecycle?.dispose();
    _engine.dispose();
  }
}
