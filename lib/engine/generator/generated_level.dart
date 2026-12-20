import '../level/level_spec.dart';

/// A level from the generator, with the taps of its reference solution.
final class GeneratedLevel {
  const GeneratedLevel({required this.level, required this.solution});

  final LevelSpec level;

  /// Bus ids in tap order; winning without boosters (roadmap 8.4).
  final List<int> solution;
}
