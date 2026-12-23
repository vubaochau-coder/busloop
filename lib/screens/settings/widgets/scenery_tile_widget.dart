import 'package:flutter/material.dart';

import '../../../game/ambience/ambience.dart';
import '../../../widgets/pixel_icon.dart';
import '../../../widgets/pixel_icon_widget.dart';
import '../../../widgets/pixel_palette.dart';
import '../../../widgets/pixel_pressable_widget.dart';
import '../../home/widgets/home_scene_painter.dart';
import 'scenery_weather_painter.dart';

/// One scenery choice (roadmap 6.2): a still of the home scene in
/// [ambience], framed, with [label] under it; a picked tile has a yellow
/// frame and a check.
class SceneryTileWidget extends StatelessWidget {
  const SceneryTileWidget({
    super.key,
    required this.ambience,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Ambience ambience;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// The scene drawn for the still, in sprite pixels: the station's
  /// middle with two lamps and a strip of sky above.
  static const _scene = Size(84, HomeScenePainter.groundHeight + 22);

  /// The part shown: the top, down to the first lane of the road.
  static const _shown = Size(84, 80);

  /// Two seconds into the scene, when rain and snow are well spread.
  static const _moment = AlwaysStoppedAnimation<double>(2);

  static const _pickedFrame = Color(0xFFF2B630);

  @override
  Widget build(BuildContext context) {
    final frame = selected ? _pickedFrame : PixelPalette.outline;
    return PixelPressableWidget(
      onTap: onTap,
      color: selected ? PixelPressableWidget.pickedColor : null,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: frame, width: 3),
                  ),
                  child: AspectRatio(
                    aspectRatio: _shown.width / _shown.height,
                    child: ClipRect(
                      child: CustomPaint(
                        foregroundPainter: SceneryWeatherPainter(ambience),
                        child: _still(),
                      ),
                    ),
                  ),
                ),
                if (selected)
                  const Positioned(
                    right: 0,
                    top: 0,
                    child: ColoredBox(
                      color: _pickedFrame,
                      child: Padding(
                        padding: EdgeInsets.all(1),
                        child: PixelIconWidget(PixelIcon.check, size: 14),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The home scene drawn one sprite pixel to one point, then scaled down
  /// to the tile.
  Widget _still() => FittedBox(
    fit: BoxFit.cover,
    alignment: Alignment.topCenter,
    child: SizedBox.fromSize(
      size: _scene,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: HomeScenePainter(
            unit: 1,
            clock: _moment,
            ambience: ambience,
          ),
        ),
      ),
    ),
  );
}
