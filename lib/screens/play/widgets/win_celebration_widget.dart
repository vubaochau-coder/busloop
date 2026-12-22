import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../engine/model/bus_color.dart';
import '../../../game/bus_palette.dart';
import '../celebration/win_burst.dart';
import '../play_celebration.dart';
import 'win_burst_painter.dart';

/// Wraps the win sheet: pixel confetti over the whole screen, then the
/// [coins] fly from the sheet into the wallet on the HUD, which counts
/// them as they land. More coins (doubled by an ad) fly in when [coins]
/// grows. With animations turned off the coins land at once.
class WinCelebrationWidget extends StatefulWidget {
  const WinCelebrationWidget({
    super.key,
    required this.coins,
    required this.celebration,
    required this.child,
  });

  final int coins;
  final PlayCelebration celebration;
  final Widget child;

  /// Seconds before the first coin takes off: the sheet has slid in.
  static const double coinDelay = 0.42;

  static final confettiColors = [
    for (final color in BusColor.values) color.fill,
    const Color(0xFFFFFFFF),
    const Color(0xFFFFE36B),
  ];

  @override
  State<WinCelebrationWidget> createState() => _WinCelebrationWidgetState();
}

class _WinCelebrationWidgetState extends State<WinCelebrationWidget>
    with SingleTickerProviderStateMixin {
  final WinBurst _burst = WinBurst();
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final OverlayPortalController _portal = OverlayPortalController();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  /// Coins won but not sent flying yet.
  int _waiting = 0;
  bool _thrown = false;

  @override
  void initState() {
    super.initState();
    _waiting = widget.coins;
    _portal.show();
    _ticker.start();
  }

  @override
  void didUpdateWidget(WinCelebrationWidget old) {
    super.didUpdateWidget(old);
    if (widget.coins <= old.coins) return;
    _waiting += widget.coins - old.coins;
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
    return box is RenderBox && box.hasSize ? box : null;
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    final overlay = _boxOf(Overlay.maybeOf(context)?.context);
    if (!_thrown && overlay != null) {
      _thrown = true;
      if (!_still) {
        _burst.throwConfetti(overlay.size, WinCelebrationWidget.confettiColors);
      }
    }
    if (_waiting > 0 &&
        (_still || _burst.clock >= WinCelebrationWidget.coinDelay)) {
      _send(overlay);
    }
    widget.celebration.land(_burst.update(dt));
    if (_waiting == 0 && _burst.coins.isEmpty && _burst.clock > 1) {
      widget.celebration.settle();
      if (_burst.isDone) _ticker.stop();
    }
    _frame.value++;
  }

  /// Sends the waiting coins from the sheet to the wallet, or lands them
  /// at once when either is not on screen or animations are off.
  void _send(RenderBox? overlay) {
    final amount = _waiting;
    _waiting = 0;
    final from = _boxOf(widget.celebration.coinKey.currentContext);
    final to = _boxOf(widget.celebration.walletKey.currentContext);
    if (_still || overlay == null || from == null || to == null) {
      widget.celebration.land(amount);
      return;
    }
    Offset centerOf(RenderBox box) =>
        overlay.globalToLocal(box.localToGlobal(box.size.center(Offset.zero)));
    // Aim at the coin icon, at the left of the wallet.
    final wallet = centerOf(to) - Offset(to.size.width / 2 - 10, 0);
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
