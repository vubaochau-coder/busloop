import 'package:busloop/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the app starts on the home screen', (tester) async {
    await tester.pumpWidget(const BusLoopApp());
    expect(find.text('Pixel Bus Loop'), findsOneWidget);
  });
}
