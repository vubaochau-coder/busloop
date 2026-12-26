import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:busloop/economy/bus_skin.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/painters/bus_sprite_painter.dart';
import 'package:busloop/game/scene/stage_drive.dart';
import 'package:busloop/screens/shop/widgets/bus_stage_painter.dart';
import 'package:busloop/screens/shop/widgets/skin_preview_painter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<Uint8List> drawn(Size size, void Function(Canvas) paint) async {
    final recorder = PictureRecorder();
    paint(Canvas(recorder));
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    return (await image.toByteData())!.buffer.asUint8List();
  }

  test('a card shows the race car with its driver, the rest as in the lot', () {
    const size = Size(96, 32);
    return Future.wait([
      for (final skin in BusSkin.values)
        () async {
          final card = await drawn(
            size,
            (canvas) =>
                SkinPreviewPainter(skin, sideways: true).paint(canvas, size),
          );
          final bus = await drawn(
            size,
            (canvas) => BusSpritePainter(32, skin: skin).paint(
              canvas,
              const Pose(Offset(48, 16), math.pi / 2),
              BusColor.blue,
              3,
              6,
              arrow: skin != BusSkin.raceCar,
            ),
          );
          expect(card, bus, reason: skin.name);
        }(),
    ]);
  });

  test('the race car on the stage shows its driver before it drives', () async {
    const size = Size(320, StageDrive.height);
    final drive = StageDrive(BusSkin.raceCar);
    final stage = await drawn(
      size,
      (canvas) => BusStagePainter(drive).paint(canvas, size),
    );
    expect(drive.started, isFalse);
    // The same with the mover drawn once more, as on the road.
    const mover = StageDrive.mover;
    final again = await drawn(size, (canvas) {
      BusStagePainter(drive).paint(canvas, size);
      canvas.clipRect(
        Rect.fromCenter(center: drive.pose.center, width: 50, height: 20),
      );
      const BusSpritePainter(
        StageDrive.tile,
        skin: BusSkin.raceCar,
      ).paint(canvas, drive.pose, mover.color, mover.length, mover.capacity);
    });
    var changed = 0;
    for (var i = 0; i < stage.length; i++) {
      if ((stage[i] - again[i]).abs() > 90) changed++;
    }
    expect(changed, 0, reason: 'no arrow under it');
  });
}
