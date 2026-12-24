import 'package:equatable/equatable.dart';

import 'mechanic.dart';

/// How far the player got (roadmap 3.3, `busloop_progress_v1`).
final class Progress extends Equatable {
  const Progress({
    this.levelNumber = 1,
    this.levelsWon = 0,
    this.jams = 0,
    this.revives = 0,
    this.mechanicsSeen = const {},
  });

  /// Reads `{"v":1,...}`; `null` when unreadable.
  static Progress? fromJson(Map<String, Object?> json) {
    final level = json['levelNumber'];
    final won = json['levelsWon'];
    final jams = json['jams'];
    final revives = json['revives'];
    if (json['v'] != 1 || level is! int || level < 1) return null;
    if (won is! int || jams is! int || revives is! int) return null;
    return Progress(
      levelNumber: level,
      levelsWon: won,
      jams: jams,
      revives: revives,
      mechanicsSeen: _mechanics(json['mechanicsSeen']),
    );
  }

  /// Names of mechanics, unknown ones left out (saved by a newer app).
  static Set<Mechanic> _mechanics(Object? json) => {
    if (json is List)
      for (final mechanic in Mechanic.values)
        if (json.contains(mechanic.name)) mechanic,
  };

  /// The level being played (the next one after a win).
  final int levelNumber;
  final int levelsWon;
  final int jams;
  final int revives;

  /// Mechanics whose card was shown (roadmap 4.9).
  final Set<Mechanic> mechanicsSeen;

  Progress copyWith({
    int? levelNumber,
    int? levelsWon,
    int? jams,
    int? revives,
    Set<Mechanic>? mechanicsSeen,
  }) => Progress(
    levelNumber: levelNumber ?? this.levelNumber,
    levelsWon: levelsWon ?? this.levelsWon,
    jams: jams ?? this.jams,
    revives: revives ?? this.revives,
    mechanicsSeen: mechanicsSeen ?? this.mechanicsSeen,
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'levelNumber': levelNumber,
    'levelsWon': levelsWon,
    'jams': jams,
    'revives': revives,
    'mechanicsSeen': [for (final mechanic in mechanicsSeen) mechanic.name],
  };

  @override
  List<Object?> get props => [
    levelNumber,
    levelsWon,
    jams,
    revives,
    mechanicsSeen,
  ];
}
