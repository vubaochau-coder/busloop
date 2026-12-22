import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Gives [builder] a clock in seconds that ticks every frame while the
/// home screen shows, and stands still when the system asks for fewer
/// animations.
class HomeClockWidget extends StatefulWidget {
  const HomeClockWidget({super.key, required this.builder});

  final Widget Function(BuildContext context, ValueListenable<double> clock)
  builder;

  @override
  State<HomeClockWidget> createState() => _HomeClockWidgetState();
}

class _HomeClockWidgetState extends State<HomeClockWidget>
    with SingleTickerProviderStateMixin {
  final _clock = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker(
    (elapsed) => _clock.value = elapsed.inMicroseconds / 1e6,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _clock);
}
