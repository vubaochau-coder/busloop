import 'dart:ui';

/// Turns a pixel map (one string per row, one letter per pixel) into an
/// image: each letter found in [colors] becomes one pixel of that color,
/// any other letter stays transparent.
Image bakePixels(List<String> rows, Map<String, Color> colors) {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final paint = Paint()..isAntiAlias = false;
  for (var y = 0; y < rows.length; y++) {
    for (var x = 0; x < rows[y].length; x++) {
      final color = colors[rows[y][x]];
      if (color == null) continue;
      paint.color = color;
      canvas.drawRect(Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1), paint);
    }
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(rows.first.length, rows.length);
  picture.dispose();
  return image;
}
