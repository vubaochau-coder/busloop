import 'dart:typed_data';
import 'dart:ui';

import 'package:busloop/game/motion/pose.dart';
import 'package:busloop/game/painters/signal_lamp_painter.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const side = 80;

  /// Color of the picture [x], [y] pixels from the middle of the bus.
  Future<int Function(double x, double y)> drawn({
    double now = 0,
    int signal = 0,
    bool backing = false,
  }) async {
    final recorder = PictureRecorder();
    const SignalLampPainter(1).paint(
      Canvas(recorder),
      const Pose(Offset(side / 2, side / 2), 0),
      2,
      now,
      side: signal,
      backing: backing,
    );
    final image = await recorder.endRecording().toImage(side, side);
    final ByteData data = (await image.toByteData())!;
    return (x, y) {
      final at = (y + side / 2).floor() * side + (x + side / 2).floor();
      return data.getUint32(at * 4);
    };
  }

  const amber = 0xFFA62BFF;
  const white = 0xFFFFFFFF;
  final half = busPixelLength(2) / 2;
  const across = SignalLampPainter.signalSide;
  // Dark half of a blink.
  const dark = 1.5 / SignalLampPainter.blinks;

  test('signals on the side of the bend only, front and back', () async {
    for (final signal in [-1, 1]) {
      final at = await drawn(signal: signal);
      for (final y in [2.5 - half, half - 3.5]) {
        expect(at(signal * across, y), amber);
        expect(at(-signal * across, y), 0);
      }
    }
  });

  test('the signals blink', () async {
    final at = await drawn(signal: 1, now: dark);
    expect(at(across, 2.5 - half), 0);
  });

  test('backing out lights both sides and steady white lights', () async {
    final lit = await drawn(backing: true);
    expect(lit(across, 2.5 - half), amber);
    expect(lit(-across, 2.5 - half), amber);
    final off = await drawn(backing: true, now: dark);
    expect(off(across, 2.5 - half), 0);
    for (final x in [-4.0, 4.0]) {
      expect(lit(x, half - 1), white);
      expect(off(x, half - 1), white);
    }
  });

  test('straight on shows nothing', () async {
    final at = await drawn();
    expect(at(across, 2.5 - half), 0);
  });
}
