import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Starts Firebase on Android (roadmap 3.1) and Crashlytics: native crashes
/// plus Dart errors Flutter catches without closing the app. Reports are
/// sent from release builds only.
///
/// Never throws: without Firebase (web, a build without
/// `android/app/google-services.json`) the game runs with no crash reports,
/// no analytics and the packaged Remote Config defaults.
abstract final class FirebaseBoot {
  /// Call once, after `WidgetsFlutterBinding.ensureInitialized()`. True
  /// when Firebase is ready.
  static Future<bool> start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      await Firebase.initializeApp();
      final crashlytics = FirebaseCrashlytics.instance;
      await crashlytics.setCrashlyticsCollectionEnabled(kReleaseMode);
      if (kReleaseMode) {
        FlutterError.onError = crashlytics.recordFlutterFatalError;
        PlatformDispatcher.instance.onError = (error, stack) {
          unawaited(crashlytics.recordError(error, stack, fatal: true));
          return true;
        };
      }
      return true;
    } on Object catch (error) {
      debugPrint('Firebase unavailable: $error');
      return false;
    }
  }
}
