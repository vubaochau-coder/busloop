import 'package:busloop/data/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings survive JSON', () {
    const settings = Settings(speed: 2, sound: false, haptics: false);
    expect(Settings.fromJson(settings.toJson()), settings);
  });

  test('settings from before stage 6 keep sound and vibration on', () {
    expect(Settings.fromJson({'v': 1, 'speed': 2}), const Settings(speed: 2));
  });

  test('unreadable settings are refused', () {
    expect(Settings.fromJson({'v': 2, 'speed': 1}), isNull);
    expect(Settings.fromJson({'v': 1, 'speed': 3}), isNull);
    expect(Settings.fromJson({'v': 1, 'speed': 1, 'sound': 'on'}), isNull);
  });
}
