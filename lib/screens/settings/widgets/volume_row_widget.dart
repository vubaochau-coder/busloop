import 'package:flutter/material.dart';

import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';

/// One volume of the settings sheet: an icon that turns it off or back on
/// in one tap, its name and a slider (roadmap 5).
class VolumeRowWidget extends StatelessWidget {
  const VolumeRowWidget({
    super.key,
    required this.id,
    required this.label,
    required this.iconOn,
    required this.iconOff,
    required this.tooltipOn,
    required this.tooltipOff,
    required this.level,
    required this.onToggle,
    required this.onChanged,
    required this.onChangeEnd,
  });

  /// Names the icon (`<id>-icon`) and the slider (`<id>-slider`).
  final String id;
  final String label;
  final PixelIcon iconOn;
  final PixelIcon iconOff;

  /// Tooltip of the icon while off (turns on) and while on (turns off).
  final String tooltipOn;
  final String tooltipOff;

  /// The volume heard, `0` to `100`; `0` shows the off icon.
  final int level;
  final VoidCallback onToggle;

  /// While dragging, then once let go.
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onChangeEnd;

  static const _gold = Color(0xFFE0A800);

  @override
  Widget build(BuildContext context) {
    final on = level > 0;
    return Row(
      children: [
        IconButton(
          key: ValueKey('$id-icon'),
          onPressed: onToggle,
          tooltip: on ? tooltipOff : tooltipOn,
          iconSize: 32,
          icon: PixelIconWidget(on ? iconOn : iconOff),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _slider(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _slider(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 6,
        activeTrackColor: _gold,
        inactiveTrackColor: PixelPalette.paperMuted.withValues(alpha: 0.35),
        thumbColor: PixelPalette.paperInk,
        overlayColor: _gold.withValues(alpha: 0.2),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        tickMarkShape: SliderTickMarkShape.noTickMark,
      ),
      child: Slider(
        key: ValueKey('$id-slider'),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
        value: level.toDouble(),
        max: 100,
        divisions: 20,
        semanticFormatterCallback: (value) => '${value.round()}%',
        onChanged: (value) => onChanged(value.round()),
        onChangeEnd: (value) => onChangeEnd(value.round()),
      ),
    );
  }
}
