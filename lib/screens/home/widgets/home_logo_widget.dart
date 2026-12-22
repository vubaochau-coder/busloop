import 'package:flutter/widgets.dart';

import 'home_logo_painter.dart';

/// The game's pixel logo, "PIXEL" over "BUS LOOP", as wide as it may be;
/// read out as [label].
class HomeLogoWidget extends StatelessWidget {
  const HomeLogoWidget({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      header: true,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: HomeLogoPainter.columns / HomeLogoPainter.rows,
        child: CustomPaint(
          painter: HomeLogoPainter(
            pixelRatio: MediaQuery.devicePixelRatioOf(context),
          ),
        ),
      ),
    );
  }
}
