import 'package:busloop/widgets/pixel_icon.dart';
import 'package:busloop/widgets/pixel_icon_painter.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps the rects drawn, ignores everything else.
class _RecordingCanvas implements Canvas {
  final rects = <Rect>[];

  @override
  void drawRect(Rect rect, Paint paint) => rects.add(rect);

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Set<double> _physicalWidths(List<Rect> rects, double ratio) => {
  for (final r in rects) (r.width * ratio * 1000).roundToDouble() / 1000,
};

void main() {
  test('every map pixel is the same whole number of physical pixels', () {
    for (final (side, ratio) in [(18.0, 2.75), (24.0, 2.75), (20.0, 3.0)]) {
      final canvas = _RecordingCanvas();
      PixelIconPainter(
        PixelIcon.crown,
        devicePixelRatio: ratio,
      ).paint(canvas, Size.square(side));
      final widths = _physicalWidths(canvas.rects, ratio);
      expect(widths, hasLength(1), reason: '$side at $ratio');
      expect(widths.single, widths.single.roundToDouble());
      final bounds = canvas.rects.reduce((a, b) => a.expandToInclude(b));
      expect(bounds.right, lessThanOrEqualTo(side));
      expect(bounds.left, greaterThanOrEqualTo(0));
    }
  });

  test('the icon is centred in its square', () {
    final canvas = _RecordingCanvas();
    const PixelIconPainter(
      PixelIcon.check,
      devicePixelRatio: 2,
    ).paint(canvas, const Size.square(24));
    // 24 dp at 2x is 48 px: 3 px a map pixel, 48 px wide, no margin.
    expect(canvas.rects.first.width, 1.5);
  });

  test('without a ratio, edges snap to whole logical pixels', () {
    final canvas = _RecordingCanvas();
    const PixelIconPainter(PixelIcon.coin).paint(canvas, const Size.square(32));
    for (final r in canvas.rects) {
      expect(r.left, r.left.roundToDouble());
      expect(r.width, 2);
    }
  });
}
