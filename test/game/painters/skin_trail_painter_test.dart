import 'dart:ui';

import 'package:busloop/game/ambience/day_phase.dart';
import 'package:busloop/game/painters/skin_trail_painter.dart';
import 'package:busloop/game/scene/dust_puff.dart';
import 'package:busloop/game/scene/skid_mark.dart';
import 'package:busloop/game/scene/skin_trails.dart';
import 'package:flutter_test/flutter_test.dart';

/// The road of the lot by day and by night, roughly.
const _roads = {
  DayPhase.day: Color(0xFF2E333A),
  DayPhase.night: Color(0xFF111524),
};

void main() {
  test('tire marks and dust stand out from the road, day and night', () async {
    for (final MapEntry(key: phase, value: road) in _roads.entries) {
      final trails = SkinTrails()
        ..marks.add(SkidMark(const Offset(0, 4), const Offset(20, 4), 0))
        ..puffs.add(
          DustPuff(
            position: const Offset(10, 14),
            velocity: Offset.zero,
            size: 4,
          ),
        );
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder)..drawColor(road, BlendMode.src);
      SkinTrailPainter(2, phase: phase)
        ..paintMarks(canvas, trails, 0)
        ..paintDust(canvas, trails);
      final image = await recorder.endRecording().toImage(20, 20);
      final bytes = (await image.toByteData())!;
      int green(int x, int y) => bytes.getUint8((y * 20 + x) * 4 + 1);
      final ground = green(1, 18);
      expect((green(10, 4) - ground).abs(), greaterThan(15), reason: '$phase');
      expect(green(10, 14) - ground, greaterThan(50), reason: '$phase');
    }
  });
}
