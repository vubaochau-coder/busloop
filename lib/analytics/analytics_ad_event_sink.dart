import '../ads/ad_event_sink.dart';
import '../ads/ad_events.dart';
import '../ads/debug_ad_event_sink.dart';
import 'analytics_sink.dart';

/// Turns ad events into analytics events: `ad_shown` per placement, and
/// `ad_impression` with the revenue of each impression (the event name
/// Firebase uses for ad revenue). Every event also goes to [next].
class AnalyticsAdEventSink implements AdEventSink {
  const AnalyticsAdEventSink(this.sink, {this.next = const DebugAdEventSink()});

  final AnalyticsSink sink;
  final AdEventSink next;

  @override
  void onEvent(AdEvent event) {
    next.onEvent(event);
    final where = {
      'ad_format': event.format.name,
      if (event.placement != null) 'placement': event.placement!.id,
      if (event.adSource != null) 'ad_source': event.adSource!,
    };
    switch (event) {
      case AdShown():
        sink.log('ad_shown', where);
      case AdPaid(:final valueMicros, :final currencyCode):
        sink.log('ad_impression', {
          ...where,
          'ad_platform': 'AdMob',
          'value': valueMicros / 1e6,
          'currency': currencyCode,
        });
      default:
        break;
    }
  }
}
