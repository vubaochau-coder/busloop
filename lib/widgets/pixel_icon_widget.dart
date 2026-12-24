import 'package:flutter/widgets.dart';

import 'pixel_icon.dart';
import 'pixel_icon_painter.dart';

/// A [PixelIcon] in a square [size] wide; without a size it takes the
/// size of the surrounding [IconTheme], so it can stand in for an `Icon`.
/// Every map pixel is drawn the same whole number of physical pixels wide,
/// so the icon stays crisp at any size.
class PixelIconWidget extends StatelessWidget {
  const PixelIconWidget(this.icon, {super.key, this.size, this.semanticLabel});

  final PixelIcon icon;
  final double? size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final side = size ?? IconTheme.of(context).size ?? 24;
    final ratio = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: SizedBox.square(
        dimension: side,
        child: CustomPaint(
          painter: PixelIconPainter(icon, devicePixelRatio: ratio),
        ),
      ),
    );
  }
}
