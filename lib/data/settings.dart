import 'package:equatable/equatable.dart';

/// The player's settings (roadmap 3.3, `busloop_settings_v1`).
final class Settings extends Equatable {
  const Settings({this.speed = 1, this.sound = true, this.haptics = true});

  /// Reads `{"v":1,...}`; `null` when unreadable. Sound and vibration are
  /// on when missing (saved before stage 6).
  static Settings? fromJson(Map<String, Object?> json) {
    final speed = json['speed'];
    final sound = json['sound'] ?? true;
    final haptics = json['haptics'] ?? true;
    if (json['v'] != 1 || (speed != 1 && speed != 2)) return null;
    if (sound is! bool || haptics is! bool) return null;
    return Settings(speed: speed! as int, sound: sound, haptics: haptics);
  }

  /// 1 or 2: the 1x / 2x button.
  final int speed;
  final bool sound;
  final bool haptics;

  Settings copyWith({int? speed, bool? sound, bool? haptics}) => Settings(
    speed: speed ?? this.speed,
    sound: sound ?? this.sound,
    haptics: haptics ?? this.haptics,
  );

  Map<String, Object?> toJson() => {
    'v': 1,
    'speed': speed,
    'sound': sound,
    'haptics': haptics,
  };

  @override
  List<Object?> get props => [speed, sound, haptics];
}
