import 'package:busloop/data/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings survive JSON', () {
    const settings = Settings(sound: false, haptics: false, language: 'vi');
    expect(Settings.fromJson(settings.toJson()), settings);
    expect(Settings.fromJson(const Settings().toJson()), const Settings());
  });

  test('settings from before stage 11 follow the phone language', () {
    expect(Settings.fromJson({'v': 1, 'sound': false})?.language, isNull);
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
    expect(Settings.fromJson({'v': 1, 'language': 3}), isNull);
  });
}
