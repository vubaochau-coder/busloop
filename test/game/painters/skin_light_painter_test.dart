import 'dart:ui';

import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/game/ambience/day_phase.dart';
import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/painters/skin_light_painter.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('headlights are no brighter where the two beams cross', () async {
    const scale = 4;
    const size = 200;
    const length = 2;
    const middle = size / 2;
    final front = middle + (1 - busPixelLength(length) / 2) * scale;
    for (final phase in DayPhase.values) {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)
        ..drawColor(const Color(0xFF111524), BlendMode.src);
      SkinLightPainter(scale.toDouble(), phase: phase).paint(
        canvas,
        const Pose(Offset(middle, middle), 0),
        length,
        BusSkin.city,
        0,
      );
      final image = await recorder.endRecording().toImage(size, size);
      final bytes = (await image.toByteData())!;

      /// The light [side] sprite pixels from the middle, ten ahead.
      int light(double side) {
        final x = (middle + side * scale).round();
        final y = (front - 10 * scale).round();
        return bytes.getUint8((y * size + x) * 4 + 1);
      }

      final lamp = light(SkinLightPainter.lampSide);
      expect(lamp, greaterThan(0x15 + 10), reason: '$phase');
      expect(light(0), closeTo(lamp, 2), reason: '$phase');
    }
  });
}
