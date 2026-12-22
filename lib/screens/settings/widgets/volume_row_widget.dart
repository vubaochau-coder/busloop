import 'package:flutter/material.dart';

import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_pressable_widget.dart';
import '../../../widgets/pixel_slider_widget.dart';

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

  @override
  Widget build(BuildContext context) {
    final on = level > 0;
    // Icon and name sit where the other settings rows put theirs; the
    // slider runs under the name, to the right edge of the toggle.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Tooltip(
              message: on ? tooltipOff : tooltipOn,
              child: PixelPressableWidget(
                key: ValueKey('$id-icon'),
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: PixelIconWidget(on ? iconOn : iconOff, size: 32),
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        _slider(context),
      ],
    );
  }

  Widget _slider(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(52, 0, 6, 4),
      child: PixelSliderWidget(
        key: ValueKey('$id-slider'),
        value: level,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      ),
    );
  }
}
