/// Level sizes offered by the prototype (roadmap 9: level 1, early, later).
enum LevelPreset {
  small(label: '120 khách', perColor: 20, lanes: 3),
  medium(label: '240 khách', perColor: 40, lanes: 4),
  large(label: '360 khách', perColor: 60, lanes: 3);

  const LevelPreset({
    required this.label,
    required this.perColor,
    required this.lanes,
  });

  final String label;

  /// Passengers of each of the six colors.
  final int perColor;

  final int lanes;
}
