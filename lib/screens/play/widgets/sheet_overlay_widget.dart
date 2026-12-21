import 'package:flutter/material.dart';

import '../../../widgets/pixel_sheet_widget.dart';

/// A pixel sheet sliding up from the bottom of the arena, the arena
/// dimmed above it; the booster bar under the arena stays in reach. The
/// sheet scrolls when its text is too long for a small arena.
class SheetOverlayWidget extends StatelessWidget {
  const SheetOverlayWidget({
    super.key,
    this.title,
    this.titleColor,
    this.leading,
    required this.children,
  });

  final String? title;
  final Color? titleColor;
  final Widget? leading;
  final List<Widget> children;

  static const _slide = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final sheet = PixelSheetWidget(
      title: title,
      leading: leading,
      titleColor: titleColor ?? const Color(0xFF2A2F36),
      children: children,
    );
    return ColoredBox(
      color: Colors.black38,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SingleChildScrollView(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: _slide,
            curve: Curves.easeOutCubic,
            builder: (context, offset, child) => FractionalTranslation(
              translation: Offset(0, offset),
              child: child,
            ),
            child: sheet,
          ),
        ),
      ),
    );
  }
}
