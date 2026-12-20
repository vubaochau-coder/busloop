import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

import 'analytics_sink.dart';

/// Sends events to Firebase Analytics; failures are only printed.
final class FirebaseAnalyticsSink implements AnalyticsSink {
  FirebaseAnalyticsSink([FirebaseAnalytics? analytics])
    : _analytics = analytics ?? FirebaseAnalytics.instance;

  final FirebaseAnalytics _analytics;

  @override
  void log(String name, Map<String, Object> parameters) {
    unawaited(
      _analytics
          .logEvent(name: name, parameters: parameters)
          .catchError((Object e) => debugPrint('Analytics $name: $e')),
    );
  }
}
