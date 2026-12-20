import 'package:flutter/foundation.dart';

import 'ad_event_sink.dart';
import 'ad_events.dart';

/// Logs ad events in debug builds.
class DebugAdEventSink implements AdEventSink {
  const DebugAdEventSink();

  @override
  void onEvent(AdEvent event) {
    if (!kDebugMode) return;
    final where = [
      event.format.name,
      if (event.placement != null) event.placement!.id,
      if (event.adSource != null) event.adSource!,
    ].join(' / ');
    final detail = switch (event) {
      AdPaid(:final valueMicros, :final currencyCode) =>
        ' ${valueMicros / 1e6} $currencyCode',
      AdLoadFailed(:final message) ||
      AdShowFailed(:final message) => ' $message',
      _ => '',
    };
    debugPrint('[ads] ${event.runtimeType} $where$detail');
  }
}
