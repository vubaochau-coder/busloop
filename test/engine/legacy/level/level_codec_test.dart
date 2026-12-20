import 'package:busloop/engine/legacy/generator/level_generator.dart';
import 'package:busloop/engine/legacy/level/level_hash.dart';
import 'package:busloop/engine/legacy/level/level_spec_codec.dart';
import 'package:busloop/engine/legacy/level/seed_list.dart';
import 'package:test/test.dart';

void main() {
  test('a level survives JSON and keeps its hash', () {
    final spec = const LevelGenerator().build(7, 2);
    final back = const LevelSpecCodec().decode(
      const LevelSpecCodec().encode(spec),
    );
    expect(back.columns, spec.columns);
    expect(back.lanes, spec.lanes);
    expect(const LevelHash().of(back), const LevelHash().of(spec));
  });

  test('the hash changes when one passenger changes', () {
    final a = const LevelGenerator().build(7, 2);
    final b = const LevelGenerator().build(7, 3);
    expect(const LevelHash().of(a), isNot(const LevelHash().of(b)));
  });

  test('the seed list survives JSON', () {
    const list = SeedList(generatorVersion: 1, seeds: [null, 3, 0, 12]);
    final back = SeedList.decode(list.encode());
    expect(back.generatorVersion, 1);
    expect(back.seeds, list.seeds);
    expect(back.seedOf(1), isNull);
    expect(back.seedOf(2), 3);
    expect(back.seedOf(9), isNull);
  });
}
