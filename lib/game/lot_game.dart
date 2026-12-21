import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../engine/level/level_spec.dart';
import '../engine/rules/board.dart';
import '../engine/rules/board_event.dart';
import '../engine/rules/board_status.dart';
import '../engine/rules/tap_result.dart';
import 'layout/scene_layout.dart';
import 'lot_component.dart';
import 'lot_cue.dart';
import 'motion/route_planner.dart';
import 'scene/lot_scene.dart';
import 'lot_texts.dart';

/// The Flame game of one level (roadmap 4, 5): taps go to the engine, which
/// resolves them at once; the scene replays the events in time. No rule
/// lives here.
class LotGame extends FlameGame {
  LotGame({required LevelSpec level, this.onCue, this.onSettled})
    : board = Board.fromLevel(level),
      _level = level {
    scene = _newScene();
  }

  /// Called for every sound or vibration moment.
  void Function(LotCue cue)? onCue;

  /// Called when every animation has played out after a change: the screen
  /// then looks at [Board.status].
  VoidCallback? onSettled;

  /// While set, a tap on a bus in the lot picks it (booster Crane) instead
  /// of sending it.
  void Function(int busId)? onPick;

  Board board;
  LevelSpec _level;
  late LotScene scene;
  SceneLayout? layout;

  /// Physical pixels per logical pixel, for sharp sprites.
  double devicePixelRatio = 1;

  /// Taps that sent a bus since the level started (for analytics).
  int taps = 0;

  /// Bumped whenever the HUD may need to redraw.
  final ValueNotifier<int> revision = ValueNotifier(0);

  bool _settled = true;
  int _shownPassengers = -1;

  /// Words drawn over the game, in the player's language.
  LotTexts get texts => _texts;
  set texts(LotTexts value) {
    _texts = value;
    scene.texts = value;
  }

  LotTexts _texts = LotTexts.english;

  bool get isPicking => onPick != null;

  /// Whether the board and the screen agree: nothing left to animate.
  bool get isSettled => scene.isSettled;

  @override
  Color backgroundColor() => const Color(0xFF2A2F36);

  @override
  Future<void> onLoad() async => add(LotComponent());

  /// Starts [level] from the beginning.
  void start(LevelSpec level) {
    _level = level;
    board = Board.fromLevel(level);
    scene = _newScene();
    taps = 0;
    onPick = null;
    _settled = true;
    if (hasLayout) _relayout(size);
    revision.value++;
  }

  /// The same level from the start.
  void restart() => start(_level);

  /// Plays the events of a booster or a revive.
  void play(List<BoardEvent> events) {
    scene.play(events);
    _settled = false;
    revision.value++;
  }

  void tapAt(Offset point) {
    final tile = layout?.tileAt(point);
    if (tile == null) return;
    final bus = board.lot.busAt(tile.$1, tile.$2);
    if (bus == null) return;
    final pick = onPick;
    if (pick != null) {
      onPick = null;
      pick(bus.id);
      return;
    }
    if (board.status != BoardStatus.playing) return;
    _send(bus.id);
  }

  /// Whether a bus may leave the lot now: a bay place shows free. While
  /// the station looks full the tap is refused like a full station, even
  /// if the engine already freed a bay (roadmap 4.2, 4.8).
  bool get canSendNow => scene.hasFreePlace;

  void _send(int busId) {
    final bus = board.lot.busById(busId)!;
    final result = board.lot.blockerOf(bus) == null && !canSendNow
        ? const TapStationFull()
        : board.tapBus(busId);
    switch (result) {
      case TapBlocked(:final blocker):
        scene.effects.blocked(busId, blocker.id, scene.clock);
        onCue?.call(LotCue.refused);
      case TapStationFull():
        refuseStationFull();
      case TapAccepted(:final events):
        taps++;
        onCue?.call(LotCue.tap);
        play(events);
    }
  }

  /// Shows that the station has no bay for one more bus.
  void refuseStationFull() {
    final l = layout;
    if (l == null) return;
    scene.effects
      ..stationAlarmAt = scene.clock
      ..say(
        texts.stationFull,
        Offset(l.size.width / 2, (l.stationTop + l.stationBottom) / 2),
        scene.clock,
        color: const Color(0xFFFF8A7A),
        fontSize: 18,
      );
    onCue?.call(LotCue.refused);
  }

  @override
  void update(double dt) {
    super.update(dt);
    scene.update(dt);
    final shown = scene.passengersLeft;
    if (shown != _shownPassengers) {
      _shownPassengers = shown;
      revision.value++;
    }
    if (!_settled && scene.isSettled) {
      _settled = true;
      onSettled?.call();
    }
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _relayout(size);
  }

  void _relayout(Vector2 size) {
    final fitted = SceneLayout.fit(
      size: Size(size.x, size.y),
      pixelRatio: devicePixelRatio,
      lotWidth: board.lot.width,
      lotHeight: board.lot.height,
      columnCount: board.columns.length,
    );
    layout = fitted;
    scene.planner = RoutePlanner(fitted);
  }

  LotScene _newScene() => LotScene(
    board: board,
    planner: RoutePlanner(
      layout ??
          SceneLayout.fit(
            size: const Size(360, 640),
            pixelRatio: 1,
            lotWidth: board.lot.width,
            lotHeight: board.lot.height,
            columnCount: board.columns.length,
          ),
    ),
    onCue: (cue) => onCue?.call(cue),
  )..texts = _texts;
}
