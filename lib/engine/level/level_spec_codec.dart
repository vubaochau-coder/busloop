import 'dart:convert';

import '../model/bus_color.dart';
import '../model/card_spot.dart';
import '../model/key_spot.dart';
import '../model/lock_kind.dart';
import 'barrier_codec.dart';
import 'bus_codec.dart';
import 'level_spec.dart';

/// Reads and writes levels drawn by hand (`assets/levels/level_<N>.json`,
/// roadmap 8.5). Columns are strings of color letters from the curb out.
final class LevelSpecCodec {
  const LevelSpecCodec();

  /// Color letters in [BusColor] order.
  static const String letters = 'rbygpo';

  LevelSpec decode(String source) =>
      fromJson(jsonDecode(source) as Map<String, dynamic>);

  String encode(LevelSpec level) =>
      const JsonEncoder.withIndent('  ').convert(toJson(level));

  LevelSpec fromJson(Map<String, dynamic> json) {
    final buses = (json['buses'] as List).cast<Map<String, dynamic>>();
    return LevelSpec(
      width: json['width'] as int,
      height: json['height'] as int,
      bayCount: json['bayCount'] as int,
      seed: (json['seed'] as int?) ?? 0,
      buses: [
        for (var i = 0; i < buses.length; i++) BusCodec.fromJson(i, buses[i]),
      ],
      columns: [
        for (final column in (json['columns'] as List).cast<String>())
          [for (final letter in column.split('')) _color(letter)],
      ],
      keys: [
        for (final json in ((json['keys'] as List?) ?? const []))
          _keySpot(json as Map<String, dynamic>),
      ],
      barriers: [
        for (final json in ((json['barriers'] as List?) ?? const []))
          BarrierCodec.fromJson(json as Map<String, dynamic>),
      ],
      cards: [
        for (final json in ((json['cards'] as List?) ?? const []))
          _cardSpot(json as Map<String, dynamic>),
      ],
    );
  }

  Map<String, Object?> toJson(LevelSpec level) => {
    'width': level.width,
    'height': level.height,
    'bayCount': level.bayCount,
    'seed': level.seed,
    'buses': [for (final bus in level.buses) BusCodec.toJson(bus)],
    'columns': [
      for (final column in level.columns)
        column.map((color) => letters[color.index]).join(),
    ],
    if (level.keys.isNotEmpty)
      'keys': [
        for (final spot in level.keys)
          {'column': spot.column, 'row': spot.row, 'lock': spot.lock.name},
      ],
    if (level.barriers.isNotEmpty)
      'barriers': [
        for (final barrier in level.barriers) BarrierCodec.toJson(barrier),
      ],
    if (level.cards.isNotEmpty)
      'cards': [
        for (final spot in level.cards)
          {'column': spot.column, 'row': spot.row, 'lock': spot.lock.name},
      ],
  };

  KeySpot _keySpot(Map<String, dynamic> json) => KeySpot(
    column: json['column'] as int,
    row: json['row'] as int,
    lock: LockKind.values.byName(json['lock'] as String),
  );

  CardSpot _cardSpot(Map<String, dynamic> json) => CardSpot(
    column: json['column'] as int,
    row: json['row'] as int,
    lock: LockKind.values.byName(json['lock'] as String),
  );

  BusColor _color(String letter) {
    final index = letters.indexOf(letter);
    if (index < 0) throw FormatException('unknown color letter', letter);
    return BusColor.values[index];
  }
}
