import 'package:equatable/equatable.dart';

/// The player said no to version [versionCode]: not asked again for it
/// before [until]. A newer version is asked right away.
final class UpdateSnooze extends Equatable {
  const UpdateSnooze({required this.versionCode, required this.until});

  /// Reads `{"v":1,...}`; `null` when unreadable.
  static UpdateSnooze? fromJson(Map<String, Object?> json) {
    final versionCode = json['versionCode'];
    final until = json['until'];
    if (json['v'] != 1 || versionCode is! int || until is! int) return null;
    return UpdateSnooze(
      versionCode: versionCode,
      until: DateTime.fromMillisecondsSinceEpoch(until, isUtc: true),
    );
  }

  final int versionCode;
  final DateTime until;

  /// Whether version [code] should not be asked at [now].
  bool covers(int code, DateTime now) =>
      code <= versionCode && now.isBefore(until);

  Map<String, Object?> toJson() => {
    'v': 1,
    'versionCode': versionCode,
    'until': until.millisecondsSinceEpoch,
  };

  @override
  List<Object?> get props => [versionCode, until];
}
