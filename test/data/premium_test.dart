import 'package:busloop/data/premium.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('purchases survive JSON', () {
    const premium = Premium(adsRemoved: true, unclaimedPacks: 2);
    expect(Premium.fromJson(premium.toJson()), premium);
    const due = Premium(adsRemoved: true, coinsDue: true);
    expect(Premium.fromJson(due.toJson()), due);
  });

  test('saves from before the Premium coins have none due', () {
    final premium = Premium.fromJson({
      'v': 1,
      'adsRemoved': true,
      'unclaimedPacks': 0,
    });
    expect(premium, const Premium(adsRemoved: true));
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
  });
}
