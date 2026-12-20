import 'dart:convert';

import '../../model/bus_color.dart';
import 'level_spec.dart';

/// Reads and writes levels drawn by hand (`assets/levels/level_<N>.json`).
///
/// Columns and lanes are strings of one letter per color (`r b y g p o`, in
/// [BusColor] order), columns curb first, lanes front first.
final class LevelSpecCodec {
  const LevelSpecCodec();

  static const String _letters = 'rbygpo';

  LevelSpec decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    List<List<BusColor>> rows(String key) => [
      for (final text in (json[key] as List).cast<String>())
        [for (final letter in text.split('')) _color(letter)],
    ];
    return LevelSpec(
      columns: rows('columns'),
      lanes: rows('lanes'),
      capacity: json['capacity'] as int? ?? 20,
      maxLoopBuses: json['maxLoopBuses'] as int? ?? 5,
      visibleRows: json['visibleRows'] as int? ?? 12,
    );
  }

  String encode(LevelSpec spec) {
    String text(List<BusColor> colors) =>
        colors.map((color) => _letters[color.index]).join();
    return const JsonEncoder.withIndent('  ').convert({
      'columns': [for (final column in spec.columns) text(column)],
      'lanes': [for (final lane in spec.lanes) text(lane)],
      'capacity': spec.capacity,
      'maxLoopBuses': spec.maxLoopBuses,
      'visibleRows': spec.visibleRows,
    });
  }

  static BusColor _color(String letter) {
    final index = _letters.indexOf(letter);
    if (index < 0) throw FormatException('unknown color letter "$letter"');
    return BusColor.values[index];
  }
}
