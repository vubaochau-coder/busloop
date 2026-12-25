import 'package:busloop/data/settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings survive JSON', () {
    const settings = Settings(sound: false, language: 'vi');
    expect(Settings.fromJson(settings.toJson()), settings);
    expect(Settings.fromJson(const Settings().toJson()), const Settings());
  });

  test('settings from before stage 11 follow the phone language', () {
    expect(Settings.fromJson({'v': 1, 'sound': false})?.language, isNull);
  });

  test('settings from before stage 6 keep sound on', () {
    expect(Settings.fromJson({'v': 1, 'speed': 2}), const Settings());
  });

  test('the speed of the loop game is ignored', () {
    expect(
      Settings.fromJson({'v': 1, 'speed': 2, 'sound': false}),
      const Settings(sound: false),
    );
  });

  test('volumes and music survive JSON', () {
    const settings = Settings(soundVolume: 35, music: false, musicVolume: 80);
    expect(Settings.fromJson(settings.toJson()), settings);
    expect(settings.musicLevel, 0);
    expect(settings.soundLevel, 35);
  });

  test('settings from before the settings sheet play music quietly', () {
    final settings = Settings.fromJson({'v': 1, 'sound': false})!;
    expect(settings.music, isTrue);
    expect(settings.musicLevel, Settings.defaultMusicVolume);
    expect(settings.soundVolume, Settings.maxVolume);
    expect(settings.soundLevel, 0);
  });

  test('the vibration of older versions is ignored', () {
    expect(
      Settings.fromJson({'v': 1, 'haptics': false, 'sound': false}),
      const Settings(sound: false),
    );
  });

  test('the bus effects survive JSON and are on when missing', () {
    const settings = Settings(busEffects: false);
    expect(Settings.fromJson(settings.toJson()), settings);
    expect(Settings.fromJson({'v': 1})?.busEffects, isTrue);
    expect(Settings.fromJson({'v': 1, 'busEffects': 3})?.busEffects, isTrue);
  });

  test('unreadable settings are refused', () {
    expect(Settings.fromJson({'v': 1, 'music': 'on'}), isNull);
    expect(Settings.fromJson({'v': 1, 'musicVolume': 101}), isNull);
    expect(Settings.fromJson({'v': 1, 'soundVolume': -1}), isNull);
    expect(Settings.fromJson({'v': 1, 'soundVolume': 0.5}), isNull);
    expect(Settings.fromJson({'v': 2}), isNull);
    expect(Settings.fromJson({'v': 1, 'sound': 'on'}), isNull);
    expect(Settings.fromJson({'v': 1, 'language': 3}), isNull);
  });

  test('the scenery survives JSON and is automatic when missing', () {
    const settings = Settings(scenePhase: 'night', sceneWeather: 'snow');
    expect(Settings.fromJson(settings.toJson()), settings);
    final old = Settings.fromJson({'v': 1, 'sound': false})!;
    expect(old.scenePhase, isNull);
    expect(old.sceneWeather, isNull);
  });

  test('an unknown scenery choice falls back to automatic', () {
    final settings = Settings.fromJson({
      'v': 1,
      'scenePhase': 'noon',
      'sceneWeather': 3,
    })!;
    expect(settings.scenePhase, isNull);
    expect(settings.sceneWeather, isNull);
  });

  test('rain, no longer offered, reads as automatic weather', () {
    final settings = Settings.fromJson({'v': 1, 'sceneWeather': 'rain'})!;
    expect(settings.sceneWeather, isNull);
  });

  test('the bus and passenger skins picked are saved by name', () {
    const settings = Settings(busSkin: 'rocket');
    expect(Settings.fromJson(settings.toJson())?.busSkin, 'rocket');
    expect(const Settings().toJson(), isNot(contains('busSkin')));
    expect(Settings.fromJson({'v': 1, 'busSkin': 3})?.busSkin, isNull);
    const dressed = Settings(passengerSkin: 'astronaut');
    expect(Settings.fromJson(dressed.toJson())?.passengerSkin, 'astronaut');
    expect(const Settings().toJson(), isNot(contains('passengerSkin')));
    expect(
      Settings.fromJson({'v': 1, 'passengerSkin': 3})?.passengerSkin,
      isNull,
    );
  });
}
