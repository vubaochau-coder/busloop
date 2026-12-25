import '../engine/level/board_codec.dart';
import '../engine/level/level_spec.dart';
import '../engine/level/level_spec_codec.dart';
import '../engine/rules/board.dart';

/// A level left before its end, to go on with it later (roadmap 3.3,
/// `busloop_unfinished_v1`): the main run's or a daily challenge day's.
final class UnfinishedLevel {
  const UnfinishedLevel({
    required this.levelNumber,
    required this.level,
    required this.board,
    this.adReviveUsed = false,
    this.jammed = false,
    this.taps = 0,
    this.seconds = 0,
  });

  /// Reads `{"v":1,...}`; `null` for another version or an invalid level.
  /// Throws on anything else unreadable.
  static UnfinishedLevel? fromJson(Map<String, Object?> json) {
    if (json['v'] != 1) return null;
    final level = const LevelSpecCodec().fromJson(
      json['level'] as Map<String, dynamic>,
    );
    if (level.problems().isNotEmpty) return null;
    return UnfinishedLevel(
      levelNumber: json['levelNumber'] as int,
      level: level,
      board: BoardCodec.fromJson(json['board'] as Map<String, dynamic>),
      adReviveUsed: json['adReviveUsed'] as bool,
      jammed: json['jammed'] as bool,
      taps: json['taps'] as int,
      seconds: json['seconds'] as int,
    );
  }

  final int levelNumber;

  /// The level from its start, to restart it.
  final LevelSpec level;

  /// The board as it was left.
  final Board board;

  /// Whether the revive by ad of this level was used (roadmap 4.6).
  final bool adReviveUsed;

  /// Whether the jam card was showing: that jam is already counted.
  final bool jammed;

  /// Taps and seconds played so far, for analytics.
  final int taps;
  final int seconds;

  Map<String, Object?> toJson() => {
    'v': 1,
    'levelNumber': levelNumber,
    'level': const LevelSpecCodec().toJson(level),
    'board': BoardCodec.toJson(board),
    'adReviveUsed': adReviveUsed,
    'jammed': jammed,
    'taps': taps,
    'seconds': seconds,
  };
}
