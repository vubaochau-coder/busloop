import 'dart:ui';

import '../ambience/ambience.dart';
import '../ambience/day_phase.dart';
import '../ambience/weather.dart';
import '../station/station_look.dart';
import '../layout/scene_layout.dart';
import '../scene/scenery_spot.dart';
import 'ambience_painter.dart';
import 'fence_painter.dart';
import 'scenery_painter.dart';
import 'station_painter.dart';
import 'street_lamp_painter.dart';
import 'terminal_painter.dart';
import 'weather_detail_painter.dart';
import 'zone_floor_painter.dart';

/// The ground of the scene (roadmap 5, 6.2): the terminal, grass, the
/// tiled passenger zone between two railings, curb line, station with its bay frames, roads, the
/// lot grid, the fence between the road and the ring, and plants on the
/// lawn around the ring, street lamps lit at night, in the light of the
/// [Ambience] (roadmap 6.2), snow lying in winter (no flakes falling over
/// the buses): the bay frames are drawn after the light, so that their
/// warning colors stay bright.
final class GroundPainter {
  const GroundPainter(this.layout);

  final SceneLayout layout;

  /// Lawn around the ring road, darker than the passenger zone.
  static const _lawn = Color(0xFF2F5640);
  static const _grass = Color(0xFF3D6B4F);
  static const _curb = Color(0xFFC9B98F);
  static const _stationColor = Color(0xFF4A4F57);
  static const _road = Color(0xFF30343B);
  static const _dash = Color(0x8CE8E2CF);
  static const _lot = Color(0xFF3A3F47);
  static const _grid = Color(0x14FFFFFF);

  void paint(
    Canvas canvas,
    StationLook look,
    Color bayLine, {
    required double clock,
    required List<ScenerySpot> scenery,
    List<({Offset at, double pixel})> lamps = const [],
    Ambience ambience = Ambience.clearDay,
  }) {
    final l = layout;
    final width = l.size.width;
    final fill = Paint();
    canvas.drawRect(Offset.zero & l.size, fill..color = _lawn);
    canvas.drawRect(Rect.fromLTRB(0, 0, width, l.curbY), fill..color = _grass);
    ZoneFloorPainter(l).paint(canvas);
    canvas.drawRect(
      Rect.fromLTRB(0, l.curbY, width, l.stationBottom),
      fill..color = _stationColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, l.curbY, width, l.zoneTile * 0.15),
      fill..color = _curb,
    );
    _roads(canvas);
    _lotGrid(canvas);
    FencePainter(l).paint(canvas);
    final terminal = TerminalPainter(l)..paint(canvas, clock);
    final snowman = ambience.weather == Weather.snow
        ? WeatherDetailPainter.snowmanSpot(scenery)
        : null;
    SceneryPainter([
      for (final spot in scenery)
        if (!identical(spot, snowman)) spot,
    ], butterflies: ambience == Ambience.clearDay).paint(canvas, clock);
    final streetLamps = StreetLampPainter(lamps)..paintPosts(canvas);
    final air = AmbiencePainter(ambience, pixel: l.zoneTile / 16);
    if (!air.isPlain) {
      air
        ..paintLight(canvas, Offset.zero & l.size)
        ..paintSky(
          canvas,
          Rect.fromLTRB(0, 0, width, terminal.skyBottom),
          clock,
        );
      WeatherDetailPainter(l).paint(canvas, ambience, scenery);
      if (ambience.phase == DayPhase.night) {
        terminal.paintLights(canvas, clock);
        streetLamps.paintGlow(canvas);
      }
    }
    StationPainter(l).paint(canvas, look, bayLine);
  }

  /// The road Đ across the screen and the ring T, R, B, L around the lot.
  void _roads(Canvas canvas) {
    final l = layout;
    final paint = Paint()..color = _road;
    final half = l.ring / 2;
    final left = l.ringLeftX - half;
    final right = l.ringRightX + half;
    final top = l.roadBottom;
    final bottom = l.lotBottom + l.ring;
    canvas
      ..drawRect(Rect.fromLTWH(0, l.roadTop, l.size.width, l.roadHeight), paint)
      ..drawRect(Rect.fromLTRB(left, top, right, l.lotTop), paint)
      ..drawRect(Rect.fromLTRB(left, l.lotBottom, right, bottom), paint)
      ..drawRect(Rect.fromLTRB(left, top, left + l.ring, bottom), paint)
      ..drawRect(Rect.fromLTRB(right - l.ring, top, right, bottom), paint);
    paint.color = _dash;
    final y = l.roadCenterY - 1;
    for (var x = 6.0; x < l.size.width; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, y, 10, 2), paint);
    }
  }

  void _lotGrid(Canvas canvas) {
    final l = layout;
    final lot = Rect.fromLTWH(
      l.lotLeft,
      l.lotTop,
      l.lotWidth * l.tile,
      l.lotHeight * l.tile,
    );
    final paint = Paint()..color = _lot;
    canvas.drawRect(lot, paint);
    paint.color = _grid;
    for (var x = 1; x < l.lotWidth; x++) {
      canvas.drawRect(
        Rect.fromLTWH(lot.left + x * l.tile, lot.top, 1, lot.height),
        paint,
      );
    }
    for (var y = 1; y < l.lotHeight; y++) {
      canvas.drawRect(
        Rect.fromLTWH(lot.left, lot.top + y * l.tile, lot.width, 1),
        paint,
      );
    }
  }
}
