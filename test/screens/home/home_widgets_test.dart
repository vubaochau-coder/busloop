import 'package:busloop/screens/home/widgets/home_clock_widget.dart';
import 'package:busloop/screens/home/widgets/wordmark_pixels.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('wordmark', () {
    test('is a rectangle of known colors', () {
      final rows = wordmarkRows;
      expect(rows, isNotEmpty);
      for (final row in rows) {
        expect(row.length, rows.first.length);
        for (final letter in row.split('')) {
          expect(
            letter == '.' || wordmarkColors.containsKey(letter),
            isTrue,
            reason: 'unknown letter $letter',
          );
        }
      }
    });

    test('has the outlined, shaded gold word', () {
      final all = wordmarkRows.join();
      for (final letter in ['k', 'S', 'l', 'y', 'd']) {
        expect(all, contains(letter));
      }
    });

    test('outlines the top row of the gold letters', () {
      final rows = wordmarkRows;
      final firstGold = rows.indexWhere((row) => row.contains('l'));
      expect(firstGold, 1);
      expect(rows.first, isNot(contains('l')));
      // R, U, M, B, U, S: each starts with shine on its first row.
      expect(RegExp('l+').allMatches(rows[firstGold]).length, greaterThan(6));
    });
  });

  group('home clock', () {
    Future<double> clockAfter(WidgetTester tester, bool still) async {
      late ValueListenable<double> seen;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: HomeClockWidget(
            builder: (context, clock) {
              seen = clock;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      return seen.value;
    }

    testWidgets('ticks while the home screen shows', (tester) async {
      expect(await clockAfter(tester, false), greaterThan(1));
    });

    testWidgets('stands still when animations are off', (tester) async {
      expect(await clockAfter(tester, true), 0);
    });
  });
}
