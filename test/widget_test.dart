import 'package:busloop/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the app opens the prototype play screen', (tester) async {
    await tester.pumpWidget(const BusLoopApp());
    await tester.pump();
    expect(find.text('0 / 240'), findsOneWidget);
    expect(find.text('0/5'), findsOneWidget);
    expect(find.text('1x'), findsOneWidget);
  });
}
