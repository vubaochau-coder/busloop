import 'package:equatable/equatable.dart';

/// The player's settings (roadmap 3.3, `busloop_settings_v1`).
final class Settings extends Equatable {
  const Settings({this.sound = true, this.haptics = true});

  /// Reads `{"v":1,...}`; `null` when unreadable. Sound and vibration are
  /// on when missing (saved before stage 6). The `speed` of the loop game
  /// (1x / 2x) may still be there and is ignored.
  static Settings? fromJson(Map<String, Object?> json) {
    final sound = json['sound'] ?? true;
    final haptics = json['haptics'] ?? true;
    if (json['v'] != 1 || sound is! bool || haptics is! bool) return null;
    return Settings(sound: sound, haptics: haptics);
  }

  final bool sound;
  final bool haptics;

  Settings copyWith({bool? sound, bool? haptics}) =>
      Settings(sound: sound ?? this.sound, haptics: haptics ?? this.haptics);

  Map<String, Object?> toJson() => {'v': 1, 'sound': sound, 'haptics': haptics};

  @override
  List<Object?> get props => [sound, haptics];
}
