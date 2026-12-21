import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

import 'remote_keys.dart';
import 'remote_values.dart';

/// Firebase Remote Config. Fetched values apply from the next start
/// (activate first, fetch in the background), so prices never change in the
/// middle of a session.
final class FirebaseRemoteValues implements RemoteValues {
  FirebaseRemoteValues._(this._config);

  final FirebaseRemoteConfig _config;

  /// Activates the last fetched values and fetches new ones for next time.
  /// Never throws: on failure the packaged defaults are used.
  static Future<RemoteValues?> load() async {
    try {
      final config = FirebaseRemoteConfig.instance;
      await config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: kReleaseMode
              ? const Duration(hours: 12)
              : Duration.zero,
        ),
      );
      await config.setDefaults(RemoteKeys.defaults);
      await config.activate();
      // In the background: the values apply from the next start.
      unawaited(
        config.fetch().catchError((Object e) => debugPrint('Remote fetch: $e')),
      );
      return FirebaseRemoteValues._(config);
    } on Object catch (error) {
      debugPrint('Remote Config unavailable: $error');
      return null;
    }
  }

  @override
  int intOf(String key) {
    final value = _config.getInt(key);
    // A missing or negative value falls back to the packaged default.
    return value > 0 ? value : RemoteKeys.defaults[key]!;
  }
}
