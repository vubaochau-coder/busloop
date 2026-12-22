import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../play/celebration/win_burst.dart';
import '../../play/widgets/win_burst_painter.dart';

/// Wraps the daily reward sheet: when [coins] grows, that many coins fly
/// from [fromKey] (today's day) to [toKey] (the wallet on the home screen),
/// over the whole screen, and [onLand] counts them as they arrive. With
/// animations turned off, or either end off screen, they land at once.
class DailyCoinFlightWidget extends StatefulWidget {
  const DailyCoinFlightWidget({
    super.key,
    required this.coins,
    required this.fromKey,
    required this.toKey,
    required this.onLand,
    required this.child,
  });

  final int coins;
  final GlobalKey fromKey;
  final GlobalKey? toKey;
  final ValueChanged<int> onLand;
  final Widget child;

  /// Seconds before the first coin takes off: the tick has popped in.
  static const double delay = 0.25;

  @override
  State<DailyCoinFlightWidget> createState() => _DailyCoinFlightState();
}

class _DailyCoinFlightState extends State<DailyCoinFlightWidget>
    with SingleTickerProviderStateMixin {
  final WinBurst _burst = WinBurst();
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final OverlayPortalController _portal = OverlayPortalController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _sendAt = 0;

  /// Coins to send that have not taken off yet.
  int _waiting = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _portal.show();
  }

  @override
  void didUpdateWidget(DailyCoinFlightWidget old) {
    super.didUpdateWidget(old);
    if (widget.coins <= old.coins) return;
    _waiting += widget.coins - old.coins;
    _sendAt = _burst.clock + DailyCoinFlightWidget.delay;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  RenderBox? _boxOf(BuildContext? context) {
    final box = context?.findRenderObject();
    return box is RenderBox && box.hasSize && box.attached ? box : null;
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_waiting > 0 && (_still || _burst.clock >= _sendAt)) _send();
    final landed = _burst.update(dt);
    if (landed > 0) widget.onLand(landed);
    if (_waiting == 0 && _burst.isDone) _ticker.stop();
    _frame.value++;
  }

  void _send() {
    final amount = _waiting;
    _waiting = 0;
    final overlay = _boxOf(Overlay.maybeOf(context)?.context);
    final from = _boxOf(widget.fromKey.currentContext);
    final to = _boxOf(widget.toKey?.currentContext);
    if (_still || overlay == null || from == null || to == null) {
      widget.onLand(amount);
      return;
    }
    Offset centerOf(RenderBox box) =>
        overlay.globalToLocal(box.localToGlobal(box.size.center(Offset.zero)));
    // Aim at the coin icon, at the left of the wallet.
    final wallet = centerOf(to) - Offset(to.size.width / 2 - 18, 0);
    _burst.sendCoins(centerOf(from), wallet, amount);
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: (context) => Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(painter: WinBurstPainter(_burst, repaint: _frame)),
        ),
      ),
      child: widget.child,
    );
  }
}
