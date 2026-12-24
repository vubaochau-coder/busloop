import 'package:busloop/engine/generator/level_generator.dart';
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
  test('daily challenge events carry the day and whether it is caught up', () {
    final sink = RecordingSink();
    GameAnalytics(sink)
      ..dailyChallengeStart(23, catchUp: true)
      ..dailyChallengeWin(24, catchUp: false, seconds: 80, taps: 30);
    expect(sink.events.map((e) => e.$1), [
      'daily_challenge_start',
      'daily_challenge_win',
    ]);
    expect(sink.events[0].$2, {'day': 23, 'catch_up': 1});
    expect(sink.events[1].$2, {
      'day': 24,
      'catch_up': 0,
      'seconds': 80,
      'taps': 30,
    });
  });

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
      'generator_version': LevelGenerator.version,
      'seconds': 95,
      'taps': 14,
    });
    expect(sink.events[3].$2['paid_with'], 'ad');
    expect(sink.events[4].$2['booster'], 'recolor');
  });

  test('coin shop purchases carry the item and price', () {
    final sink = RecordingSink();
    GameAnalytics(sink).coinShopBuy('weeklyPack', price: 100);
    expect(sink.events.single.$1, 'coin_shop_buy');
    expect(sink.events.single.$2, {'item': 'weeklyPack', 'price': 100});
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
