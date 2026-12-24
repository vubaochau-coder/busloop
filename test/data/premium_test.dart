import 'package:busloop/data/premium.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('purchases survive JSON', () {
    const premium = Premium(
      adsRemoved: true,
      packsBought: 4,
      premiumCoinGifts: 1,
      deliveredTokens: ['a', 'b'],
    );
    expect(Premium.fromJson(premium.toJson()), premium);
  });

  test('saves from before the counters keep exactly what was due', () {
    expect(
      Premium.fromJson({
        'v': 1,
        'adsRemoved': true,
        'unclaimedPacks': 2,
        'coinsDue': true,
      }),
      const Premium(adsRemoved: true, packsBought: 2, premiumCoinGifts: 1),
    );
    expect(
      Premium.fromJson({'v': 1, 'adsRemoved': true, 'unclaimedPacks': 0}),
      const Premium(adsRemoved: true),
      reason: 'before the Premium coins: none due',
    );
  });

  test('only the last delivered tokens are kept', () {
    var premium = const Premium();
    for (var i = 0; i < 30; i++) {
      premium = premium.withDelivered('$i');
    }
    expect(premium.deliveredTokens, hasLength(20));
    expect(premium.deliveredTokens.last, '29');
  });

  test('unreadable purchases are refused', () {
    expect(Premium.fromJson({'v': 1, 'adsRemoved': 'yes'}), isNull);
    expect(
      Premium.fromJson({'v': 1, 'adsRemoved': true, 'unclaimedPacks': -1}),
      isNull,
    );
    expect(
      Premium.fromJson({
        'v': 1,
        'adsRemoved': true,
        'unclaimedPacks': 0,
        'coinsDue': 1,
      }),
      isNull,
    );
    expect(
      Premium.fromJson({'v': 1, 'adsRemoved': true, 'packsBought': 'x'}),
      isNull,
    );
  });
}
