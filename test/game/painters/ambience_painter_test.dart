import 'dart:typed_data';
import 'dart:ui';

import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/ambience/ambience.dart';
import 'package:busloop/game/ambience/day_phase.dart';
import 'package:busloop/game/ambience/weather.dart';
import 'package:busloop/game/bus_palette.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/painters/ambience_painter.dart';
import 'package:busloop/game/painters/ground_painter.dart';
import 'package:busloop/game/station/station_look.dart';
import 'package:flutter_test/flutter_test.dart';

/// Draws [paint] on a [width] × [height] picture and returns its RGBA bytes.
Future<ByteData> _render(
  int width,
  int height,
  void Function(Canvas canvas) paint,
) async {
  final recorder = PictureRecorder();
  paint(Canvas(recorder));
  final image = await recorder.endRecording().toImage(width, height);
  return (await image.toByteData())!;
}

int _pixel(ByteData bytes, int width, int x, int y) {
  final i = (y * width + x) * 4;
  final r = bytes.getUint8(i);
  final g = bytes.getUint8(i + 1);
  final b = bytes.getUint8(i + 2);
  return (r << 16) | (g << 8) | b;
}

const _grass = Color(0xFF3D6B4F);
const _rgbGrass = 0x3D6B4F;

void main() {
  test('a clear day changes nothing', () async {
    final bytes = await _render(40, 40, (canvas) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 0, 40, 40),
        Paint()..color = _grass,
      );
      const AmbiencePainter(Ambience.clearDay, pixel: 2)
        ..paintLight(canvas, const Rect.fromLTWH(0, 0, 40, 40))
        ..paintSky(canvas, const Rect.fromLTWH(0, 0, 40, 20), 3)
        ..paintWeather(canvas, const Rect.fromLTWH(0, 0, 40, 40), 3);
    });
    for (var y = 0; y < 40; y += 3) {
      for (var x = 0; x < 40; x += 3) {
        expect(_pixel(bytes, 40, x, y), _rgbGrass);
      }
    }
  });

  test('dusk and night darken the ground, night the most', () async {
    Future<int> lit(DayPhase phase) async {
      final bytes = await _render(8, 8, (canvas) {
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 8, 8),
          Paint()..color = _grass,
        );
        AmbiencePainter(
          Ambience(phase, Weather.clear),
          pixel: 2,
        ).paintLight(canvas, const Rect.fromLTWH(0, 0, 8, 8));
      });
      final rgb = _pixel(bytes, 8, 4, 4);
      return (rgb >> 16) + ((rgb >> 8) & 0xFF) + (rgb & 0xFF);
    }

    const day = 0x3D + 0x6B + 0x4F;
    final dusk = await lit(DayPhase.dusk);
    final night = await lit(DayPhase.night);
    expect(dusk, lessThan(day));
    expect(night, lessThan(dusk));
  });

  test('rain and snow fall with the clock and stay in the area', () async {
    for (final weather in [Weather.rain, Weather.snow]) {
      Future<ByteData> at(double clock) => _render(120, 160, (canvas) {
        AmbiencePainter(
          Ambience(DayPhase.day, weather),
          pixel: 2,
        ).paintWeather(canvas, const Rect.fromLTWH(0, 0, 120, 120), clock);
      });
      final early = await at(1);
      final late = await at(1.5);
      var drawn = 0;
      var moved = 0;
      for (var y = 0; y < 160; y++) {
        for (var x = 0; x < 120; x++) {
          final a = early.getUint8((y * 120 + x) * 4 + 3);
          final b = late.getUint8((y * 120 + x) * 4 + 3);
          if (y >= 120) expect(a, 0, reason: '$weather below the area');
          if (a > 0) drawn++;
          if ((a > 0) != (b > 0)) moved++;
        }
      }
      expect(drawn, greaterThan(40), reason: '$weather');
      expect(moved, greaterThan(20), reason: '$weather');
    }
  });

  test('at night in the snow, bay frames keep their warning color', () async {
    final layout = SceneLayout.fit(
      size: const Size(390, 844),
      pixelRatio: 1,
      lotWidth: 7,
      lotHeight: 7,
      columnCount: 8,
    );
    const line = Color(0xFFF39C32);
    final bytes = await _render(390, 844, (canvas) {
      GroundPainter(layout).paint(
        canvas,
        const StationLook(openBays: 7, limit: 7, vipBay: null),
        line,
        clock: 0,
        scenery: const [],
        ambience: const Ambience(DayPhase.night, Weather.snow),
      );
    });
    final corner = layout.bayFrame(0).topLeft;
    expect(
      _pixel(bytes, 390, corner.dx.ceil(), corner.dy.ceil()),
      line.toARGB32() & 0xFFFFFF,
    );
  });

  test('every bus stands out from the lot as well as by day', () async {
    const lot = Color(0xFF3A3F47);
    Future<double> lotLuminance(Ambience ambience) async {
      final bytes = await _render(8, 8, (canvas) {
        canvas.drawRect(const Rect.fromLTWH(0, 0, 8, 8), Paint()..color = lot);
        AmbiencePainter(
          ambience,
          pixel: 2,
        ).paintLight(canvas, const Rect.fromLTWH(0, 0, 8, 8));
      });
      final rgb = _pixel(bytes, 8, 4, 4);
      return Color(0xFF000000 | rgb).computeLuminance();
    }

    double contrast(double a, double b) =>
        (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);

    final day = await lotLuminance(Ambience.clearDay);
    for (final phase in DayPhase.values) {
      for (final weather in Weather.values) {
        final ambience = Ambience(phase, weather);
        final ground = await lotLuminance(ambience);
        for (final color in BusColor.values) {
          final bus = color.fill.computeLuminance();
          expect(
            contrast(bus, ground),
            greaterThanOrEqualTo(contrast(bus, day) * 0.95),
            reason: '$color in $ambience',
          );
        }
      }
    }
  });
}
