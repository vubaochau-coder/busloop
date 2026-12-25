import 'dart:typed_data';
import 'dart:ui';

import 'package:busloop/game/painters/rocket_fire_painter.dart';
import 'package:busloop/game/sprites/bus_pixels.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 80;
const _length = 2;

/// Whether anything is drawn [x], [y] sprite pixels from the middle.
typedef _Lit = bool Function(double x, double y);

Future<_Lit> _fire({
  bool idle = false,
  double turn = 0,
  bool backing = false,
}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..translate(_size / 2, _size / 2);
  const RocketFirePainter().paint(
    canvas,
    _length,
    flicker: 0.5,
    idle: idle,
    turn: turn,
    backing: backing,
  );
  final image = await recorder.endRecording().toImage(_size, _size);
  final ByteData bytes = (await image.toByteData())!;
  return (x, y) {
    final column = (_size / 2 + x).floor();
    final row = (_size / 2 + y).floor();
    return bytes.getUint8((row * _size + column) * 4 + 3) > 40;
  };
}

void main() {
  final half = busPixelLength(_length) / 2;
  final nose = 7.5 - half;
  final tail = half - 7.5;

  test('straight on, only the flame behind', () async {
    final lit = await _fire();
    expect(lit(0, half + 6), isTrue);
    for (final x in [-8.0, 8.0]) {
      expect(lit(x, nose), isFalse);
      expect(lit(x, tail), isFalse);
    }
    expect(lit(4, -half - 2), isFalse);
  });

  test('in a bend, gas on the outside of the nose, a shorter flame', () async {
    for (final way in [-1.0, 1.0]) {
      final lit = await _fire(turn: way * RocketFirePainter.fullTurn);
      expect(lit(-way * 8, nose), isTrue, reason: 'pushes the nose in');
      expect(lit(way * 8, nose), isFalse);
      expect(lit(way * 8, tail), isTrue, reason: 'pushes the tail out');
      expect(lit(-way * 8, tail), isFalse);
      expect(lit(0, half + 1), isTrue);
      expect(lit(0, half + 6), isFalse);
    }
  });

  test('backing out, gas ahead of the nose and no flame', () async {
    final lit = await _fire(idle: true, backing: true);
    expect(lit(-4, -half - 1), isTrue);
    expect(lit(4, -half - 1), isTrue);
    expect(lit(0, half + 1), isFalse);
  });
}
