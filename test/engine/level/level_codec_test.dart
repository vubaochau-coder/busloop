import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_spec_codec.dart';
import 'package:busloop/engine/level/seed_list.dart';
import 'package:busloop/engine/model/heading.dart';
import 'package:test/test.dart';

import '../lot_test_helpers.dart';

void main() {
  test('a level survives encode and decode unchanged', () {
    for (final seed in [0, 1, 2]) {
      final original = const LevelGenerator().generate(30, seed);
      if (original == null) continue;
      const codec = LevelSpecCodec();
      final copy = codec.decode(codec.encode(original.level));
      expect(const LevelHash().of(copy), const LevelHash().of(original.level));
      expect(copy.problems(), isEmpty);
    }
  });

  test('columns are written as color letters from the curb out', () {
    final json = const LevelSpecCodec().encode(sampleLevel());
    expect(json, contains('"rrbb"'));
    expect(json, contains('"bbrr"'));
  });

  test('an unknown color letter is rejected', () {
    const source =
        '{"width":2,"height":2,"bayCount":1,"buses":[],"columns":["rx"]}';
    expect(() => const LevelSpecCodec().decode(source), throwsFormatException);
  });

  test('the hash sees every part of a level', () {
    final base = level(
      buses: [bus(0, 0, 0, 2, Heading.up, red)],
      columns: [
        [red, red, red, red],
      ],
    );
    final changes = [
      level(buses: [bus(0, 1, 0, 2, Heading.up, red)], columns: base.columns),
      level(buses: [bus(0, 0, 0, 2, Heading.down, red)], columns: base.columns),
      level(buses: base.buses, columns: base.columns, bayCount: 4),
      level(buses: base.buses, columns: base.columns, seed: 1),
      level(
        buses: base.buses,
        columns: [
          [red, red],
          [red, red],
        ],
      ),
    ];
    final hashes = {for (final l in changes) const LevelHash().of(l)};
    expect(hashes, hasLength(changes.length));
    expect(hashes, isNot(contains(const LevelHash().of(base))));
  });

  test('the seed list round-trips and knows levels past its end', () {
    const list = SeedList(generatorVersion: 1, seeds: [3, null, 0]);
    final copy = SeedList.decode(list.encode());
    expect(copy.generatorVersion, 1);
    expect(copy.seeds, [3, null, 0]);
    expect(copy.seedOf(1), 3);
    expect(copy.seedOf(2), isNull);
    expect(copy.seedOf(4), isNull);
  });
}
