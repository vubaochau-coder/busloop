import 'package:busloop/widgets/pixel_icon.dart';
import 'package:busloop/widgets/pixel_icon_button_widget.dart';
import 'package:busloop/widgets/pixel_loading_widget.dart';
import 'package:busloop/widgets/pixel_pressable_widget.dart';
import 'package:busloop/widgets/pixel_slider_widget.dart';
import 'package:busloop/widgets/pixel_toast_widget.dart';
import 'package:busloop/widgets/pixel_toggle_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(
  home: Scaffold(
    body: Center(child: SizedBox(width: 300, child: child)),
  ),
);

/// A slider that keeps the value it is given, as the settings sheet does.
class _Volume extends StatefulWidget {
  const _Volume(this.changes, this.ends);

  final List<int> changes;
  final List<int> ends;

  @override
  State<_Volume> createState() => _VolumeState();
}

class _VolumeState extends State<_Volume> {
  int _value = 50;

  @override
  Widget build(BuildContext context) => PixelSliderWidget(
    key: const ValueKey('slider'),
    value: _value,
    onChanged: (value) {
      widget.changes.add(value);
      setState(() => _value = value);
    },
    onChangeEnd: widget.ends.add,
  );
}

void main() {
  group('PixelSliderWidget', () {
    testWidgets('a tap at either end picks 100 or 0, saved once', (
      tester,
    ) async {
      final changes = <int>[], ends = <int>[];
      await tester.pumpWidget(_app(_Volume(changes, ends)));
      final rect = tester.getRect(find.byKey(const ValueKey('slider')));
      await tester.tapAt(rect.centerRight - const Offset(1, 0));
      await tester.pump();
      expect(changes.last, 100);
      expect(ends, [100]);
      await tester.tapAt(rect.centerLeft + const Offset(1, 0));
      await tester.pump();
      expect(ends, [100, 0]);
    });

    testWidgets('the knob jumps on touch, the value saves on lift', (
      tester,
    ) async {
      final changes = <int>[], ends = <int>[];
      await tester.pumpWidget(_app(_Volume(changes, ends)));
      final rect = tester.getRect(find.byKey(const ValueKey('slider')));
      final finger = await tester.startGesture(
        rect.centerRight - const Offset(1, 0),
      );
      await tester.pump();
      expect(changes, [100], reason: 'moves before the finger lifts');
      expect(ends, isEmpty);
      await finger.up();
      await tester.pump();
      expect(ends, [100]);
    });

    testWidgets('dragging moves in steps of 5 and ends on the last one', (
      tester,
    ) async {
      final changes = <int>[], ends = <int>[];
      await tester.pumpWidget(_app(_Volume(changes, ends)));
      await tester.drag(
        find.byKey(const ValueKey('slider')),
        const Offset(-40, 0),
      );
      await tester.pump();
      expect(changes, isNotEmpty);
      expect(changes.every((value) => value % 5 == 0), isTrue);
      expect(changes.last, lessThan(50));
      expect(ends, [changes.last]);
    });

    testWidgets('accessibility actions step the value by 5', (tester) async {
      final changes = <int>[], ends = <int>[];
      await tester.pumpWidget(_app(_Volume(changes, ends)));
      final semantics = tester.widget<Semantics>(
        find
            .descendant(
              of: find.byKey(const ValueKey('slider')),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(semantics.properties.value, '50%');
      semantics.properties.onIncrease!();
      await tester.pump();
      expect(ends, [55]);
    });
  });

  testWidgets('PixelToggleWidget flips its value on a tap', (tester) async {
    final values = <bool>[];
    await tester.pumpWidget(
      _app(PixelToggleWidget(value: true, onChanged: values.add)),
    );
    await tester.tap(find.byType(PixelToggleWidget));
    expect(values, [false]);
  });

  testWidgets('PixelIconButtonWidget has a tooltip and runs its action', (
    tester,
  ) async {
    var pressed = 0;
    await tester.pumpWidget(
      _app(
        PixelIconButtonWidget(
          icon: PixelIcon.home,
          tooltip: 'Home',
          onPressed: () => pressed++,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Home'));
    expect(pressed, 1);
  });

  testWidgets('PixelPressableWidget runs its action', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(PixelPressableWidget(onTap: () => taps++, child: const Text('Row'))),
    );
    await tester.tap(find.text('Row'));
    expect(taps, 1);
  });

  testWidgets('PixelToastWidget replaces the notice on screen', (tester) async {
    await tester.pumpWidget(_app(const SizedBox()));
    final messenger = tester.state<ScaffoldMessengerState>(
      find.byType(ScaffoldMessenger),
    );
    PixelToastWidget.show(messenger, 'First');
    await tester.pump();
    PixelToastWidget.show(messenger, 'Second', icon: PixelIcon.check);
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    expect(find.text('First'), findsNothing);
  });

  testWidgets('PixelLoadingWidget turns without settling', (tester) async {
    await tester.pumpWidget(_app(const PixelLoadingWidget()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(PixelLoadingWidget), findsOneWidget);
    await tester.pumpWidget(_app(const SizedBox()));
  });
}
