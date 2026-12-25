import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../economy/bus_skin.dart';
import '../economy/passenger_skin.dart';
import '../engine/level/level_spec.dart';
import '../engine/rules/board.dart';
import '../engine/rules/board_event.dart';
import '../engine/rules/board_status.dart';
import '../engine/rules/tap_result.dart';
import 'ambience/ambience.dart';
import 'layout/scene_layout.dart';
import 'lot_component.dart';
import 'lot_cue.dart';
import 'motion/route_planner.dart';
import 'scene/lot_scene.dart';
import 'lot_texts.dart';
import 'station/bay_lock.dart';
import 'station/station_look.dart';

/// The Flame game of one level (roadmap 4, 5): taps go to the engine, which
/// resolves them at once; the scene replays the events in time. No rule
/// lives here. A [board] given is [level] as it was left (roadmap 3.3).
class LotGame extends FlameGame {
  LotGame({
    required this.level,
    Board? board,
    this.vip = false,
    this.taps = 0,
    this.onChanged,
    this.onCue,
    this.onSettled,
    this.onBayTap,
    this.ambienceOf = _clearDay,
    this.skinOf = _cityBus,
    this.passengerSkinOf = _classicPassenger,
    this.effectsOf = _effectsOn,
  }) : board = board ?? Board.fromLevel(level, vip: vip) {
    if (vip) this.board.openVipBay();
    scene = _newScene();
    _settled = this.board.status == BoardStatus.playing;
  }

  /// Called after every change of the board, before it is played out.
  VoidCallback? onChanged;

  /// Called for every sound moment.
  void Function(LotCue cue)? onCue;

  /// Called when every animation has played out after a change: the screen
  /// then looks at [Board.status].
  VoidCallback? onSettled;

  /// Called when the player taps a locked or VIP bay place (roadmap 4.10).
  void Function(BayLock lock)? onBayTap;

  /// Gives the time of day and weather the level is drawn in (roadmap
  /// 6.2), asked every frame so that a change in the settings shows at once.
  Ambience Function() ambienceOf;

  Ambience get ambience => ambienceOf();

  static Ambience _clearDay() => Ambience.clearDay;

  /// Gives the skin buses are drawn with (roadmap 10), asked every frame
  /// so that a skin picked in the shop shows at once.
  BusSkin Function() skinOf;

  static BusSkin _cityBus() => BusSkin.city;

  /// Gives the skin passengers are drawn in (roadmap 10), asked every
  /// frame like [skinOf].
  PassengerSkin Function() passengerSkinOf;

  static PassengerSkin _classicPassenger() => PassengerSkin.classic;

  /// Whether buses show the driving effects of their skin (roadmap 10),
  /// asked every frame like [skinOf].
  bool Function() effectsOf;

  static bool _effectsOn() => true;

  /// Whether the player owns the VIP bay: levels start with it open.
  bool vip;

  /// Coins to open a locked bay, and whether an ad opens it instead.
  int bayPrice = 100;
  bool bayByAd = false;

  /// While set, a tap on a bus in the lot picks it (booster Crane) instead
  /// of sending it.
  void Function(int busId)? onPick;

  Board board;
  LevelSpec level;
  late LotScene scene;
  SceneLayout? layout;

  /// Physical pixels per logical pixel, for sharp sprites.
  double devicePixelRatio = 1;

  /// Taps that sent a bus since the level started (for analytics).
  int taps;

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

  /// What the station places show.
  StationLook get stationLook => StationLook(
    openBays: scene.bayCount,
    limit: board.station.limit,
    vipBay: board.vip ? board.baseBays : null,
    price: bayPrice,
    byAd: bayByAd,
  );

  /// Starts [level] from the beginning.
  void start(LevelSpec level) {
    this.level = level;
    board = Board.fromLevel(level, vip: vip);
    scene = _newScene();
    taps = 0;
    onPick = null;
    _settled = true;
    if (hasLayout) _relayout(size);
    revision.value++;
  }

  /// The same level from the start.
  void restart() => start(level);

  /// The Premium pack was bought: opens the VIP bay now (roadmap 4.10).
  void openVip() {
    vip = true;
    final events = board.openVipBay();
    if (events.isNotEmpty) play(events);
  }

  /// Plays the events of a booster or a revive.
  void play(List<BoardEvent> events) {
    scene.play(events);
    _settled = false;
    onChanged?.call();
    revision.value++;
  }

  void tapAt(Offset point) {
    final bay = layout?.bayAt(point);
    if (bay != null && onPick == null) {
      final lock = stationLook.lockOf(bay);
      if (lock != BayLock.open) onBayTap?.call(lock);
      return;
    }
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

  /// Whether a bus may leave the lot now: the engine has a bay for it and
  /// fewer buses wait on the road than there are places. Otherwise the tap
  /// is refused at once, like a full station (roadmap 4.2, 4.8).
  bool get canSendNow => !board.station.isFull && scene.hasRoom;

  void _send(int busId) {
    final bus = board.lot.busById(busId)!;
    final goes = bus.lock == null && board.lot.canLeave(bus);
    final result = goes && !canSendNow
        ? const TapStationFull()
        : board.tapBus(busId);
    switch (result) {
      case TapBlocked(:final blocker):
        scene.effects.blocked(busId, blocker.id, scene.clock);
        onCue?.call(LotCue.refused);
      case TapLocked(:final bus):
        scene.effects.locked(busId, scene.clock);
        scene.locks.nudge(bus.lock!, scene.clock);
        onCue?.call(LotCue.refused);
      case TapBarred(:final barrier):
        scene.effects.locked(busId, scene.clock);
        scene.barriers.nudge(barrier.lock, scene.clock);
        onCue?.call(LotCue.refused);
      case TapStationFull():
        refuseStationFull(busId: busId);
      case TapAccepted(:final events):
        taps++;
        scene.effects.bounce(busId, scene.clock);
        onCue?.call(LotCue.tap);
        play(events);
    }
  }

  /// Shows that the station has no bay for one more bus, or (with a bay
  /// free) that the road has no room for one more to wait: the bays flash,
  /// and the words show where the player looks, over the tapped bus
  /// [busId] (or the middle of the lot).
  void refuseStationFull({int? busId}) {
    final l = layout;
    if (l == null) return;
    final bus = busId == null ? null : board.lot.busById(busId);
    final at = bus == null
        ? Offset(l.size.width / 2, (l.lotTop + l.lotBottom) / 2)
        : scene.planner.lotPose(bus).center;
    // Keep the words on screen over a bus at the side of the lot.
    final x = at.dx.clamp(l.size.width * 0.25, l.size.width * 0.75);
    scene.effects
      ..stationAlarmAt = scene.clock
      ..say(
        board.station.isFull ? texts.stationFull : texts.roadFull,
        Offset(x, at.dy),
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
    if (effectsOf()) {
      scene.trails.update(scene, skinOf(), dt);
    } else {
      scene.trails.clear();
    }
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
    final fitted = _fit(Size(size.x, size.y), devicePixelRatio);
    layout = fitted;
    scene.planner = RoutePlanner(fitted);
  }

  SceneLayout _fit(Size size, double pixelRatio) => SceneLayout.fit(
    size: size,
    pixelRatio: pixelRatio,
    lotWidth: board.lot.width,
    lotHeight: board.lot.height,
    columnCount: board.columns.length,
  );

  LotScene _newScene() =>
      LotScene(
          board: board,
          planner: RoutePlanner(layout ?? _fit(const Size(360, 640), 1)),
          onCue: (cue) => onCue?.call(cue),
        )
        ..texts = _texts
        ..barriers.addOpen(level.barriers);
}
