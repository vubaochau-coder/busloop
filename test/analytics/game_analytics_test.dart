import 'package:busloop/ads/ad_events.dart';
import 'package:busloop/ads/ad_placement.dart';
import 'package:busloop/analytics/analytics_ad_event_sink.dart';
import 'package:busloop/analytics/analytics_sink.dart';
import 'package:busloop/analytics/game_analytics.dart';
import 'package:busloop/engine/commands/booster_kind.dart';
import 'package:flutter_test/flutter_test.dart';

class RecordingSink implements AnalyticsSink {
  final events = <(String, Map<String, Object>)>[];

  @override
  void log(String name, Map<String, Object> parameters) =>
      events.add((name, parameters));
}

void main() {
  test('level events carry the level, generator version, time and taps', () {
    final sink = RecordingSink();
    GameAnalytics(sink)
      ..levelStart(7, vip: true)
      ..levelWin(7, seconds: 95, taps: 14)
      ..jam(8, seconds: 2, taps: 3)
      ..revive(8, byAd: true)
      ..boosterUse(8, BoosterKind.recolor)
      ..bayOpen(8, byAd: false);
    expect(sink.events.map((e) => e.$1), [
      'level_start',
      'level_win',
      'jam',
      'revive',
      'booster_use',
      'bay_open',
    ]);
    expect(sink.events[0].$2['vip'], 1);
    expect(sink.events[5].$2['paid_with'], 'coins');
    expect(sink.events[1].$2, {
      'level_number': 7,
      'generator_version': 1,
      'seconds': 95,
      'taps': 14,
    });
    expect(sink.events[3].$2['paid_with'], 'ad');
    expect(sink.events[4].$2['booster'], 'recolor');
  });

  test('coin shop purchases carry the offer, booster and price', () {
    final sink = RecordingSink();
    GameAnalytics(sink).coinShopBuy('weekly', BoosterKind.crane, price: 50);
    expect(sink.events.single.$1, 'coin_shop_buy');
    expect(sink.events.single.$2, {
      'offer': 'weekly',
      'booster': 'crane',
      'price': 50,
    });
  });

  test('ads report shows per placement and the revenue of impressions', () {
    final sink = RecordingSink();
    AnalyticsAdEventSink(sink)
      ..onEvent(const AdLoaded(format: AdFormat.rewarded))
      ..onEvent(
        const AdShown(format: AdFormat.rewarded, placement: AdPlacement.revive),
      )
      ..onEvent(
        const AdPaid(
          format: AdFormat.interstitial,
          placement: AdPlacement.levelComplete,
          valueMicros: 2500,
          currencyCode: 'USD',
          precision: 'estimated',
        ),
      );
    expect(sink.events.map((e) => e.$1), ['ad_shown', 'ad_impression']);
    expect(sink.events[0].$2['placement'], 'revive');
    expect(sink.events[1].$2['value'], 0.0025);
    expect(sink.events[1].$2['currency'], 'USD');
  });
}
