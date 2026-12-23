import 'package:flutter/material.dart';

import '../core/title_font.dart';
import 'pixel_frame_painter.dart';
import 'pixel_palette.dart';

/// The one popup of the app (roadmap 6.3): a paper sheet across the
/// bottom of the screen, in reach of the thumb, with a pixel outline,
/// a title and its [children] stacked and centered.
class PixelSheetWidget extends StatelessWidget {
  const PixelSheetWidget({
    super.key,
    this.title,
    this.titleColor = PixelPalette.paperInk,
    this.leading,
    required this.children,
  });

  final String? title;
  final Color titleColor;

  /// Shown above the title, such as an icon.
  final Widget? leading;
  final List<Widget> children;

  /// Opens [builder]'s sheet from the bottom of the screen, for popups
  /// over a whole screen (the play overlays sit in the arena instead).
  /// A clear [barrierColor] keeps the screen behind bright, for sheets
  /// that preview a change on it.
  static Future<T?> show<T>(
    BuildContext context,
    WidgetBuilder builder, {
    Color? barrierColor,
  }) => showModalBottomSheet<T>(
    context: context,
    barrierColor: barrierColor,
    backgroundColor: Colors.transparent,
    elevation: 0,
    isScrollControlled: true,
    builder: builder,
  );

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final leading = this.leading;
    return CustomPaint(
      painter: const PixelFramePainter(
        face: PixelPalette.paper,
        highlight: Color(0xFFFFFFFF),
        openBottom: true,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: PixelPalette.paperInk),
            textAlign: TextAlign.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (leading != null) Center(child: leading),
                if (title != null)
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TitleFont.of(context, size: 40, color: titleColor),
                  ),
                const SizedBox(height: 8),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
