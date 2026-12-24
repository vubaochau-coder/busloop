// Builds assets/levels/seeds.json and test/golden/level_hashes.txt
// (roadmap 8.5): for every level number, the first seed whose level is rated
// right (random play within the range of the difficulty table, level 1 won
// in every order), and a fingerprint of every level for the golden test.
//
//   dart run tools/build_seeds.dart [--count 1000] [--workers 4]
//   dart run tools/build_seeds.dart --hashes-only
//
// --hashes-only keeps the seeds, stamps them with the current generator
// version and rewrites the hashes: for a change that only changes what the
// player sees, such as hidden buses (roadmap 4.11), or that comes on top of
// the rated level, such as locks and barriers (roadmap 4.12), where the
// seeds stay rated right.
//
// Only this tool writes the two files: once levels are released they must
// not change.
import 'dart:io';
import 'dart:isolate';

import 'package:busloop/engine/difficulty/seed_finder.dart';
import 'package:busloop/engine/generator/level_generator.dart';
import 'package:busloop/engine/level/level_hash.dart';
import 'package:busloop/engine/level/level_source.dart';
import 'package:busloop/engine/level/seed_list.dart';

const seedsPath = 'assets/levels/seeds.json';
const hashesPath = 'test/golden/level_hashes.txt';

Future<void> main(List<String> args) async {
  if (args.contains('--hashes-only')) {
    final old = SeedList.decode(File(seedsPath).readAsStringSync());
    final seeds = SeedList(
      generatorVersion: LevelGenerator.version,
      seeds: old.seeds,
    );
    File(seedsPath).writeAsStringSync(seeds.encode());
    _writeHashes(LevelSource(seeds: seeds), seeds.seeds.length);
    stdout.writeln('wrote $hashesPath for ${seeds.seeds.length} levels');
    return;
  }
  final count = _option(args, '--count', 1000);
  final workers = _option(args, '--workers', Platform.numberOfProcessors);
  final numbers = [for (var n = 1; n <= count; n++) n];
  final found = await _findAll(numbers, workers);
  final missing = [
    for (final n in numbers)
      if (found[n] == null) n,
  ];
  if (missing.isNotEmpty) {
    stderr.writeln('no seed fits levels $missing');
    exit(1);
  }
  final seeds = SeedList(
    generatorVersion: LevelGenerator.version,
    seeds: [for (final n in numbers) found[n]],
  );
  File(seedsPath).writeAsStringSync(seeds.encode());
  _writeHashes(LevelSource(seeds: seeds), count);
  stdout.writeln('wrote $seedsPath and $hashesPath for $count levels');
}

/// Seeds for [numbers], split between [workers] isolates.
Future<Map<int, int?>> _findAll(List<int> numbers, int workers) async {
  final watch = Stopwatch()..start();
  final parts = await Future.wait([
    for (var w = 0; w < workers; w++)
      Isolate.run(() {
        return {
          for (var i = w; i < numbers.length; i += workers)
            numbers[i]: const SeedFinder().find(numbers[i]),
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
