import 'ad_events.dart';

/// Receives ad events. An analytics backend can be plugged in later as a
/// new sink without touching the ad code.
abstract class AdEventSink {
  void onEvent(AdEvent event);
}
