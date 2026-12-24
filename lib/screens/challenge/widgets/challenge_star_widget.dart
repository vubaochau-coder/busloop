import 'package:flutter/material.dart';

import '../../../widgets/pixel_palette.dart';

/// The star of a solved day (roadmap 9): Flutter's rounded star in gold
/// with a thin dark rim, like the pixel outlines around it.
class ChallengeStarWidget extends StatelessWidget {
  const ChallengeStarWidget({super.key, this.size = 26});

  final double size;

  static const gold = Color(0xFFF6C531);

  @override
  Widget build(BuildContext context) {
    final glyph = String.fromCharCode(Icons.star_rounded.codePoint);
    TextStyle style({Paint? foreground, Color? color}) => TextStyle(
      fontFamily: Icons.star_rounded.fontFamily,
      package: Icons.star_rounded.fontPackage,
      fontSize: size,
      height: 1,
      color: color,
      foreground: foreground,
    );
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size / 9
      ..strokeJoin = StrokeJoin.round
      ..color = PixelPalette.outline;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(glyph, style: style(foreground: rim)),
            Text(glyph, style: style(color: gold)),
          ],
        ),
      ),
    );
  }
}
