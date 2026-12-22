import 'package:flutter/material.dart';

import 'pixel_slider_painter.dart';

/// The volume slider of the app (roadmap 6.3), drawn in pixels: tap or
/// drag anywhere on it to pick a value from `0` to `100` in steps of
/// [step]; [onChanged] runs while dragging, [onChangeEnd] once let go.
class PixelSliderWidget extends StatefulWidget {
  const PixelSliderWidget({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onChangeEnd,
    this.step = 5,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onChangeEnd;
  final int step;

  /// Height of the slider; the value bubble draws above it.
  static const double height = 44;

  @override
  State<PixelSliderWidget> createState() => _PixelSliderWidgetState();
}

class _PixelSliderWidgetState extends State<PixelSliderWidget> {
  bool _dragging = false;
  int? _last;

  int _valueAt(double x, double width) {
    const knob = PixelSliderPainter.knobWidth;
    final ratio = ((x - knob / 2) / (width - knob)).clamp(0.0, 1.0);
    final step = widget.step;
    return (ratio * 100 / step).round() * step;
  }

  void _moveTo(double x, double width) {
    final value = _valueAt(x, width);
    _last = value;
    if (value != widget.value) widget.onChanged(value);
  }

  void _end() {
    if (_dragging) setState(() => _dragging = false);
    widget.onChangeEnd(_last ?? widget.value);
    _last = null;
  }

  void _nudge(int by) {
    final value = (widget.value + by).clamp(0, 100);
    widget.onChanged(value);
    widget.onChangeEnd(value);
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    return Semantics(
      slider: true,
      value: '${widget.value}%',
      increasedValue: '${(widget.value + step).clamp(0, 100)}%',
      decreasedValue: '${(widget.value - step).clamp(0, 100)}%',
      onIncrease: () => _nudge(step),
      onDecrease: () => _nudge(-step),
      child: LayoutBuilder(
        builder: (context, constraints) => _gestures(constraints.maxWidth),
      ),
    );
  }

  Widget _gestures(double width) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) => _moveTo(details.localPosition.dx, width),
      onTapUp: (_) => _end(),
      onHorizontalDragStart: (details) {
        setState(() => _dragging = true);
        _moveTo(details.localPosition.dx, width);
      },
      onHorizontalDragUpdate: (details) =>
          _moveTo(details.localPosition.dx, width),
      onHorizontalDragEnd: (_) => _end(),
      onHorizontalDragCancel: () {
        if (_dragging) _end();
      },
      child: SizedBox(
        width: width,
        height: PixelSliderWidget.height,
        child: CustomPaint(
          painter: PixelSliderPainter(value: widget.value, dragging: _dragging),
        ),
      ),
    );
  }
}
