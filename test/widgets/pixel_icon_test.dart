import 'dart:ui' as ui;

import 'package:busloop/widgets/pixel_icon.dart';
import 'package:busloop/widgets/pixel_icon_pixels.dart';
import 'package:busloop/widgets/pixel_icon_widget.dart';
import 'package:busloop/widgets/pixel_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every icon is a 16×16 map of known letters', () {
    for (final icon in PixelIcon.values) {
      final rows = icon.rows;
      expect(rows, hasLength(16), reason: icon.name);
      for (final row in rows) {
        expect(row.length, 16, reason: '${icon.name}: $row');
        for (final letter in row.split('')) {
          expect(
            letter == '.' || pixelIconColors.containsKey(letter),
            isTrue,
            reason: '${icon.name}: letter $letter',
          );
        }
      }
    }
  });

  test('every icon has a dark outline and no stray pixel on its rim', () {
    for (final icon in PixelIcon.values) {
      final rows = icon.rows;
      for (var y = 0; y < 16; y++) {
        for (var x = 0; x < 16; x++) {
          final letter = rows[y][x];
          if (letter == '.' || letter == 'k') continue;
          bool open(int dx, int dy) {
            final nx = x + dx, ny = y + dy;
            return nx < 0 ||
                ny < 0 ||
                nx > 15 ||
                ny > 15 ||
                rows[ny][nx] == '.';
          }

          final touchesOutside =
              open(1, 0) || open(-1, 0) || open(0, 1) || open(0, -1);
          expect(
            touchesOutside,
            isFalse,
            reason: '${icon.name} ($x, $y) has no outline',
          );
        }
      }
    }
  });

  test('icons are told apart: no two share a map', () {
    final maps = {for (final icon in PixelIcon.values) icon.rows.join()};
    expect(maps, hasLength(PixelIcon.values.length));
  });

  testWidgets('takes the icon theme size and paints sharp pixels', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(
          key: key,
          child: const IconTheme(
            data: IconThemeData(size: 32),
            child: PixelIconWidget(PixelIcon.coin),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(PixelIconWidget)), const Size(32, 32));
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final bytes = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return data!;
    });
    Color at(int x, int y) {
      final i = (y * 32 + x) * 4;
      return Color.fromARGB(
        bytes!.getUint8(i + 3),
        bytes.getUint8(i),
        bytes.getUint8(i + 1),
        bytes.getUint8(i + 2),
      );
    }

    // Map pixel (5, 1) is outline, (0, 0) transparent, (7, 2) gold: each
    // is a 2×2 block at size 32.
    expect(at(10, 2), PixelPalette.outline);
    expect(at(11, 3), PixelPalette.outline);
    expect(at(0, 0).a, 0);
    expect(at(14, 4), pixelIconColors['y']);
  });
}
