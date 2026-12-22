import 'package:flutter/material.dart';

import 'pixel_frame_painter.dart';
import 'pixel_icon.dart';
import 'pixel_icon_widget.dart';
import 'pixel_palette.dart';

/// A short notice (roadmap 6.3), in place of the grey Material snack bar:
/// a paper box with a pixel outline and hard shadow, an optional [icon]
/// and the [text]. [show] floats it [bottom] pixels over the bottom of
/// the screen.
class PixelToastWidget extends StatelessWidget {
  const PixelToastWidget({super.key, required this.text, this.icon});

  final String text;
  final PixelIcon? icon;

  /// Replaces the notice on screen with [text] for [duration].
  static void show(
    ScaffoldMessengerState messenger,
    String text, {
    PixelIcon? icon,
    Duration duration = const Duration(seconds: 2),
    double bottom = 16,
  }) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: PixelToastWidget(text: text, icon: icon),
          duration: duration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          margin: EdgeInsets.fromLTRB(16, 0, 16, bottom),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    const drop = 2 * PixelPalette.unit;
    return CustomPaint(
      painter: const PixelFramePainter(
        face: PixelPalette.paper,
        highlight: Color(0xFFFFFFFF),
        depth: 2,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12 + drop),
        child: Row(
          children: [
            if (icon != null) ...[
              PixelIconWidget(icon, size: 32),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: PixelPalette.paperInk,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
