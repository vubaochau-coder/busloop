import 'dart:convert';

import '../model/bus.dart';
import '../model/bus_color.dart';
import '../model/heading.dart';
import 'level_spec.dart';

/// Reads and writes levels drawn by hand (`assets/levels/level_<N>.json`,
/// roadmap 8.5). Columns are strings of color letters from the curb out.
final class LevelSpecCodec {
  const LevelSpecCodec();

  /// Color letters in [BusColor] order.
  static const String letters = 'rbygpo';

  LevelSpec decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final buses = (json['buses'] as List).cast<Map<String, dynamic>>();
    return LevelSpec(
      width: json['width'] as int,
      height: json['height'] as int,
      bayCount: json['bayCount'] as int,
      seed: (json['seed'] as int?) ?? 0,
      buses: [for (var i = 0; i < buses.length; i++) _bus(i, buses[i])],
      columns: [
        for (final column in (json['columns'] as List).cast<String>())
          [for (final letter in column.split('')) _color(letter)],
      ],
    );
  }

  String encode(LevelSpec level) {
    final json = {
      'width': level.width,
      'height': level.height,
      'bayCount': level.bayCount,
      'seed': level.seed,
      'buses': [
        for (final bus in level.buses)
          {
            'x': bus.x,
            'y': bus.y,
            'length': bus.length,
            'heading': bus.heading.name,
            'color': bus.color.name,
            if (bus.hidden) 'hidden': true,
          },
      ],
      'columns': [
        for (final column in level.columns)
          column.map((color) => letters[color.index]).join(),
      ],
    };
    return const JsonEncoder.withIndent('  ').convert(json);
  }

  Bus _bus(int id, Map<String, dynamic> json) => Bus(
    id: id,
    x: json['x'] as int,
    y: json['y'] as int,
    length: json['length'] as int,
    heading: Heading.values.byName(json['heading'] as String),
    color: BusColor.values.byName(json['color'] as String),
    hidden: (json['hidden'] as bool?) ?? false,
  );

  BusColor _color(String letter) {
    final index = letters.indexOf(letter);
    if (index < 0) throw FormatException('unknown color letter', letter);
    return BusColor.values[index];
  }
}
