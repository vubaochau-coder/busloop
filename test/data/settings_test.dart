import 'package:busloop/data/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings survive JSON', () {
    const settings = Settings(sound: false, haptics: false);
    expect(Settings.fromJson(settings.toJson()), settings);
  });

  test('settings from before stage 6 keep sound and vibration on', () {
    expect(Settings.fromJson({'v': 1, 'speed': 2}), const Settings());
  });

  test('the speed of the loop game is ignored', () {
    expect(
      Settings.fromJson({'v': 1, 'speed': 2, 'sound': false}),
      const Settings(sound: false),
    );
  });

  test('unreadable settings are refused', () {
    expect(Settings.fromJson({'v': 2}), isNull);
    expect(Settings.fromJson({'v': 1, 'sound': 'on'}), isNull);
  });
}
