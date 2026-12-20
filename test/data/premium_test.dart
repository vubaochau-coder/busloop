import 'package:busloop/data/premium.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('purchases survive JSON', () {
    const premium = Premium(adsRemoved: true, unclaimedPacks: 2);
    expect(Premium.fromJson(premium.toJson()), premium);
  });

  test('unreadable purchases are refused', () {
    expect(Premium.fromJson({'v': 1, 'adsRemoved': 'yes'}), isNull);
    expect(
      Premium.fromJson({'v': 1, 'adsRemoved': true, 'unclaimedPacks': -1}),
      isNull,
    );
  });
}
