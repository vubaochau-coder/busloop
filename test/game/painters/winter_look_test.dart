import 'dart:ui';

import 'package:busloop/game/ambience/day_phase.dart';
import 'package:busloop/game/painters/snow_cover_painter.dart';
import 'package:busloop/game/painters/weather_detail_painter.dart';
import 'package:busloop/game/scene/holiday_prop.dart';
import 'package:busloop/game/scene/scenery_kind.dart';
import 'package:busloop/game/scene/scenery_spot.dart';
import 'package:busloop/game/sprites/snowman_pixels.dart';
import 'package:busloop/game/sprites/holiday_pixels.dart';
import 'package:busloop/game/ambience/ambience.dart';
import 'package:busloop/game/ambience/weather.dart';
import 'package:busloop/game/layout/scene_layout.dart';
import 'package:busloop/game/sprites/winter_wear_pixels.dart';
import 'package:busloop/engine/model/bus_color.dart';
import 'package:busloop/game/bus_palette.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('winter clothes are 16 × 16 and never in a bus color', () {
    for (final rows in [
      beaniePixels,
      scarfPixels,
      coatPixels,
      santaHatPixels,
    ]) {
      expect(rows, hasLength(16));
      for (final row in rows) {
        expect(row, hasLength(16));
      }
    }
    final busColors = {
      for (final color in BusColor.values) ...[color.fill, color.dark],
    };
    for (final knit in winterKnits) {
      for (final color in knit.values) {
        expect(busColors, isNot(contains(color)));
      }
    }
  });

  test('the hats and scarf are not white, lost on the passenger zone', () {
    for (final knit in winterKnits.take(3)) {
      expect(knit['w']!.computeLuminance(), lessThan(0.6));
    }
  });

  test('the snowman fits its size', () {
    expect(snowmanPixels.every((row) => row.length == 14), isTrue);
    expect(snowmanPixels, hasLength(16));
  });

  test('props stand in every other still plant\'s place, in turn', () {
    ScenerySpot spot(double y, {Rect? roam}) => ScenerySpot(
      kind: SceneryKind.values.first,
      foot: Offset(10, y),
      pixel: 1,
      phase: 0,
      roam: roam,
    );
    final layout = SceneLayout.fit(
      size: const Size(390, 760),
      pixelRatio: 1,
      lotWidth: 6,
      lotHeight: 6,
      columnCount: 6,
    );
    final spots = [
      for (var i = 0; i < 8; i++) spot(10.0 * i),
      spot(99, roam: Rect.largest),
    ];
    WeatherDetailPainter at(Weather weather, {bool holiday = false}) =>
        WeatherDetailPainter(
          layout,
          Ambience(DayPhase.day, weather, holiday: holiday),
          spots,
        );
    final winter = at(Weather.snow, holiday: true);
    expect(
      [for (final s in spots) winter.propAt(s)],
      [
        HolidayProp.snowman,
        null,
        HolidayProp.tree,
        null,
        HolidayProp.gifts,
        null,
        HolidayProp.snowman,
        null,
        null,
      ],
    );
    final christmas = at(Weather.clear, holiday: true);
    expect(christmas.propAt(spots[0]), HolidayProp.tree);
    expect(christmas.propAt(spots[2]), HolidayProp.gifts);
    expect(spots.where(christmas.replaces), hasLength(4));
    final plain = at(Weather.clear);
    expect(spots.where(plain.replaces), isEmpty);
  });

  test('every prop map is a rectangle', () {
    for (final rows in [christmasTreePixels, wreathPixels, santaHatPixels]) {
      expect(rows.map((row) => row.length).toSet(), hasLength(1));
    }
  });

  test('snow stays bright by day and darkens but stays light at night', () {
    const white = Color(0xFFFFFFFF);
    expect(SnowCoverPainter.lit(white, DayPhase.day), white);
    final night = SnowCoverPainter.lit(white, DayPhase.night);
    expect(night.computeLuminance(), greaterThan(0.4));
    expect(night.computeLuminance(), lessThan(1));
  });
}
