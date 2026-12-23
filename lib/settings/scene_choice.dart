import '../data/settings.dart';
import '../game/ambience/ambience.dart';
import '../game/ambience/day_phase.dart';
import '../game/ambience/weather.dart';

/// The scene the player's [Settings] ask for (roadmap 6.2): the time of
/// day and the weather they fixed, or automatic.
extension SceneChoice on Settings {
  DayPhase? get fixedPhase =>
      DayPhase.values.where((phase) => phase.name == scenePhase).firstOrNull;

  Weather? get fixedWeather => Weather.values
      .where((weather) => weather.name == sceneWeather)
      .firstOrNull;

  /// The ambience to draw at [local] time.
  Ambience ambienceAt(DateTime local) =>
      Ambience.at(local, phase: fixedPhase, weather: fixedWeather);
}
