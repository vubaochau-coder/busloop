import 'dart:convert';

/// The checked seed of each generated level (`assets/levels/seeds.json`,
/// roadmap 8.5): level N is built from `(N, seeds[N - 1])` by the generator
/// of [generatorVersion]. `null` marks a level drawn by hand.
final class SeedList {
  const SeedList({required this.generatorVersion, required this.seeds});

  factory SeedList.decode(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    return SeedList(
      generatorVersion: json['generatorVersion'] as int,
      seeds: (json['seeds'] as List).cast<int?>(),
    );
  }

  final int generatorVersion;
  final List<int?> seeds;

  /// The seed of [levelNumber], or `null` when it is drawn by hand or past
  /// the list.
  int? seedOf(int levelNumber) =>
      levelNumber >= 1 && levelNumber <= seeds.length
      ? seeds[levelNumber - 1]
      : null;

  String encode() {
    final buffer = StringBuffer()
      ..writeln('{')
      ..writeln('  "generatorVersion": $generatorVersion,')
      ..writeln('  "seeds": [');
    for (var i = 0; i < seeds.length; i += 20) {
      final end = i + 20 < seeds.length ? i + 20 : seeds.length;
      final row = seeds.sublist(i, end).map((seed) => '$seed').join(', ');
      buffer.writeln('    $row${end < seeds.length ? ',' : ''}');
    }
    buffer
      ..writeln('  ]')
      ..writeln('}');
    return buffer.toString();
  }
}
