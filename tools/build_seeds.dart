// Builds assets/levels/seeds.json and test/golden/level_hashes.txt
// (roadmap 8.5): for every level number, the first seed the solver can win,
// and a fingerprint of every level for the golden test.
//
//   dart run tools/build_seeds.dart [--count 1000] [--workers 4]
//
// Level 1 is drawn by hand (assets/levels/level_1.json) and must be won in
// every order of taps (roadmap 9). Only this tool writes the two files:
// once levels are released they must not change.
import 'dart:io';
import 'dart:isolate';

import 'package:busloop/engine/legacy/generator/level_generator.dart';
import 'package:busloop/engine/legacy/generator/seed_finder.dart';
import 'package:busloop/engine/legacy/level/level_hash.dart';
import 'package:busloop/engine/legacy/level/level_source.dart';
import 'package:busloop/engine/legacy/level/level_spec_codec.dart';
import 'package:busloop/engine/legacy/level/seed_list.dart';
import 'package:busloop/engine/legacy/solver/every_order_check.dart';

const seedsPath = 'assets/levels/seeds.json';
const hashesPath = 'test/golden/level_hashes.txt';
const handmade = {1: 'assets/levels/level_1.json'};

Future<void> main(List<String> args) async {
  final count = _option(args, '--count', 1000);
  final workers = _option(args, '--workers', Platform.numberOfProcessors);
  final drawn = {
    for (final entry in handmade.entries)
      entry.key: const LevelSpecCodec().decode(
        File(entry.value).readAsStringSync(),
      ),
  };
  final first = const EveryOrderCheck().run(drawn[1]!);
  if (first.losses > 0) {
    stderr.writeln('level 1 lost ${first.losses} of ${first.orders} orders');
    exit(1);
  }
  stdout.writeln('level 1: won in all ${first.orders} orders');
  final numbers = [
    for (var n = 1; n <= count; n++)
      if (!drawn.containsKey(n)) n,
  ];
  final found = await _findAll(numbers, workers, const SeedFinder());
  final hard = [
    for (final n in numbers)
      if (found[n] == null) n,
  ];
  if (hard.isNotEmpty) {
    stdout.writeln('retrying levels $hard with a larger search');
    found.addAll(await _findAll(hard, workers, _deepFinder));
  }
  final missing = [
    for (final n in numbers)
      if (found[n] == null) n,
  ];
  if (missing.isNotEmpty) {
    stderr.writeln('no winnable seed for levels $missing');
    exit(1);
  }
  final seeds = SeedList(
    generatorVersion: LevelGenerator.version,
    seeds: [for (var n = 1; n <= count; n++) found[n]],
  );
  File(seedsPath).writeAsStringSync(seeds.encode());
  _writeHashes(LevelSource(seeds: seeds, handmade: drawn), count);
  stdout.writeln('wrote $seedsPath and $hashesPath for $count levels');
}

/// Second try for levels the normal search could not win.
const _deepFinder = SeedFinder(nodeBudget: 3000, maxAttempts: 200);

/// Seeds for [numbers] found by [finder], split between [workers] isolates.
Future<Map<int, int?>> _findAll(
  List<int> numbers,
  int workers,
  SeedFinder finder,
) async {
  final watch = Stopwatch()..start();
  final parts = await Future.wait([
    for (var w = 0; w < workers; w++)
      Isolate.run(() {
        return {
          for (var i = w; i < numbers.length; i += workers)
            numbers[i]: finder.find(numbers[i]),
        };
      }),
  ]);
  stdout.writeln(
    'searched ${numbers.length} levels in ${watch.elapsed.inSeconds} s',
  );
  return {for (final part in parts) ...part};
}

void _writeHashes(LevelSource source, int count) {
  final buffer = StringBuffer()
    ..writeln('# level hash (FNV-1a of the level), see tools/build_seeds.dart');
  for (var n = 1; n <= count; n++) {
    final hash = const LevelHash().of(source.specFor(n));
    buffer.writeln('$n ${hash.toRadixString(16).padLeft(8, '0')}');
  }
  File(hashesPath).writeAsStringSync(buffer.toString());
}

int _option(List<String> args, String name, int fallback) {
  final index = args.indexOf(name);
  if (index < 0 || index + 1 >= args.length) return fallback;
  return int.parse(args[index + 1]);
}
