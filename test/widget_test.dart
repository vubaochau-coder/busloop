import 'package:busloop/app_services.dart';
import 'package:busloop/data/memory_game_store.dart';
import 'package:busloop/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the app opens on level 1, drawn by hand', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        BusLoopApp(services: AppServices(store: MemoryGameStore())),
      );
      for (var i = 0; i < 50 && find.text('Màn 1').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await tester.pump();
      }
    });
    await tester.pump();
    expect(find.text('Màn 1'), findsOneWidget);
    expect(find.text('0 / 120'), findsOneWidget);
    expect(find.text('1x'), findsOneWidget);
    expect(find.text('Màn 3'), findsOneWidget, reason: 'locked booster');
  });
}
