import 'package:busloop/ads/interstitial_policy.dart';
import 'package:busloop/ads/interstitial_policy_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DateTime now;
  InterstitialPolicy policy() => InterstitialPolicy(
    config: const InterstitialPolicyConfig(
      firstLevel: 4,
      everyWins: 2,
      minInterval: Duration(seconds: 60),
    ),
    clock: () => now,
  );

  setUp(() => now = DateTime(2026));

  test('the first levels never show an interstitial', () {
    final p = policy();
    now = now.add(const Duration(hours: 1));
    expect(
      [for (var n = 1; n <= 3; n++) p.shouldShowAfterWin(n)],
      [false, false, false],
    );
  });

  test('then one every second win', () {
    final p = policy();
    now = now.add(const Duration(minutes: 5));
    expect(p.shouldShowAfterWin(4), isFalse);
    expect(p.shouldShowAfterWin(5), isTrue);
    p.recordInterstitialShown();
    now = now.add(const Duration(minutes: 5));
    expect(p.shouldShowAfterWin(6), isFalse);
    expect(p.shouldShowAfterWin(7), isTrue);
  });

  test('never twice within the minimum interval', () {
    final p = policy();
    now = now.add(const Duration(seconds: 30));
    expect(p.shouldShowAfterWin(4), isFalse);
    expect(p.shouldShowAfterWin(5), isFalse, reason: 'only 30 s since start');
    now = now.add(const Duration(seconds: 30));
    expect(p.shouldShowAfterWin(6), isTrue, reason: 'due, not shown yet');
  });
}
