import 'package:flutter/material.dart';

import 'pixel_loading_painter.dart';

/// Shown while something loads (roadmap 6.3), in place of the Material
/// spinner: a ring of pixel blocks lit one after the other, eight steps a
/// turn, never in between.
class PixelLoadingWidget extends StatefulWidget {
  const PixelLoadingWidget({super.key});

  @override
  State<PixelLoadingWidget> createState() => _PixelLoadingWidgetState();
}

class _PixelLoadingWidgetState extends State<PixelLoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _turn,
      builder: (context, _) => CustomPaint(
        size: const Size.square(PixelLoadingPainter.side),
        painter: PixelLoadingPainter((_turn.value * 8).floor() % 8),
      ),
    );
  }
}
