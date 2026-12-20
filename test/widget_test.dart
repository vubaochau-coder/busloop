import 'package:busloop/app_services.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the app opens on level 1 with every passenger waiting', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        BusLoopApp(
          services: AppServices(store: MemoryGameStore()),
          locale: const Locale('vi'),
        ),
      );
      for (var i = 0; i < 50 && find.text('Màn 1').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });
    await tester.pump();
    expect(find.text('Màn 1'), findsOneWidget);
    final left = find.textContaining('Khách còn ');
    expect(left, findsOneWidget);
    final text = (left.evaluate().single.widget as Text).data!;
    final [shown, total] = text.substring('Khách còn '.length).split(' / ');
    expect(shown, total);
    expect(int.parse(total), greaterThanOrEqualTo(7 * 4));
    expect(find.text('Màn 3'), findsOneWidget, reason: 'locked booster');
  });
}
