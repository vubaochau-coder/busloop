import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../economy/bus_skin.dart';
import '../../../economy/passenger_skin.dart';
import '../../../economy/shop_skin.dart';
import '../../../game/scene/stage_drive.dart';
import 'bus_stage_painter.dart';
import 'passenger_stage_painter.dart';

/// The stage of the shop (roadmap 10): [skin] in motion, as it looks in
/// the lot. Stands still when the phone turns animations off.
class SkinStageWidget extends StatefulWidget {
  const SkinStageWidget({super.key, required this.skin});

  final ShopSkin skin;

  @override
  State<SkinStageWidget> createState() => _SkinStageWidgetState();
}

class _SkinStageWidgetState extends State<SkinStageWidget>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _seconds = ValueNotifier(0);
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  StageDrive? _drive;

  @override
  void initState() {
    super.initState();
    _drive = _driveOf(widget.skin);
  }

  static StageDrive? _driveOf(ShopSkin skin) =>
      skin is BusSkin ? StageDrive(skin) : null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(SkinStageWidget old) {
    super.didUpdateWidget(old);
    if (old.skin != widget.skin) _drive = _driveOf(widget.skin);
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _drive?.advance(dt);
    _seconds.value += math.min(dt, StageDrive.maxStep);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drive = _drive;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: drive != null
            ? BusStagePainter(drive, repaint: _seconds)
            : PassengerStagePainter(
                widget.skin as PassengerSkin,
                _seconds,
                dpr: MediaQuery.devicePixelRatioOf(context),
              ),
      ),
    );
  }
}
