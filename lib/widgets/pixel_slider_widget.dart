import 'package:flutter/material.dart';

import 'pixel_slider_painter.dart';

/// The volume slider of the app (roadmap 6.3), drawn in pixels: touch or
/// drag anywhere on it to pick a value from `0` to `100` in steps of
/// [step]. The knob follows the finger from the first touch;
/// [onChanged] runs as it moves, [onChangeEnd] once the finger lifts.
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
    if (!_dragging) return;
    setState(() => _dragging = false);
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
    // The knob jumps under the finger and sinks as soon as it touches;
    // dragging moves it and lifting the finger saves the value.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragDown: (details) {
        setState(() => _dragging = true);
        _moveTo(details.localPosition.dx, width);
      },
      onHorizontalDragUpdate: (details) =>
          _moveTo(details.localPosition.dx, width),
      onHorizontalDragEnd: (_) => _end(),
      onHorizontalDragCancel: _end,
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
