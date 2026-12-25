import 'dart:ui';

import '../../economy/bus_skin.dart';
import '../../economy/passenger_skin.dart';
import '../../engine/model/bus_color.dart';
import '../../engine/model/lock_kind.dart';
import '../bus_palette.dart';
import 'barrier_pixels.dart';
import 'lock_pixels.dart';
import 'passenger_pixels.dart';
import 'pixel_baker.dart';
import 'scenery_pixels.dart';
import 'skin_pixels.dart';
import '../scene/scenery_kind.dart';
import 'sprite_colors.dart';
import 'winter_wear_pixels.dart';

/// Every sprite of the scene, baked once from the pixel maps. Drawn with
/// [paintFor], which keeps the pixels sharp at any zoom.
final class SpriteSheet {
  SpriteSheet._({
    required this.passengers,
    required this.buses,
    required this.lotBuses,
    required this.hiddenBuses,
    required this.padlocks,
    required this.openPadlocks,
    required this.keys,
    required this.chain,
    required this.chainLink,
    required this.barrierPosts,
    required this.openBarrierPosts,
    required this.cards,
    required this.scenery,
    required this.winterWear,
  });

  /// The sheet, baked on first use.
  static SpriteSheet get instance => _instance ??= _bake();
  static SpriteSheet? _instance;

  /// Passengers by skin, then color (roadmap 10).
  final Map<PassengerSkin, Map<BusColor, Image>> passengers;

  /// Bus bodies by skin, then color, then length (2 or 3).
  final Map<BusSkin, Map<BusColor, Map<int, Image>>> buses;

  /// The same with the arrow on the roof (city bus only), for buses still
  /// in the lot.
  final Map<BusSkin, Map<BusColor, Map<int, Image>>> lotBuses;

  /// Gray buses with the arrow, by skin, then length, for hidden buses
  /// still hiding their color (roadmap 4.11).
  final Map<BusSkin, Map<int, Image>> hiddenBuses;

  /// Locks of locked buses, shut and sprung open, and the keys that open
  /// them, by kind (roadmap 4.12).
  final Map<LockKind, Image> padlocks;
  final Map<LockKind, Image> openPadlocks;
  final Map<LockKind, Image> keys;

  /// The chain across a locked bus, and one of its links.
  final Image chain;
  final Image chainLink;

  /// Barrier posts, shut (red light) and open (green light), and the
  /// cards that open them, by kind (roadmap 4.12).
  final Map<LockKind, Image> barrierPosts;
  final Map<LockKind, Image> openBarrierPosts;
  final Map<LockKind, Image> cards;

  /// The frames of every plant and animal around the scene.
  final Map<SceneryKind, List<Image>> scenery;

  /// Winter clothes over passengers: pink hat, brown hat, scarf, coat,
  /// Santa hat.
  final List<Image> winterWear;

  /// A paint for drawing sprites at [opacity], without smoothing.
  static Paint paintFor([double opacity = 1]) => Paint()
    ..filterQuality = FilterQuality.none
    ..isAntiAlias = false
    ..color = Color.from(alpha: opacity, red: 0, green: 0, blue: 0);

  static SpriteSheet _bake() => SpriteSheet._(
    passengers: {
      for (final skin in PassengerSkin.values)
        skin: {
          for (final color in BusColor.values)
            color: bakePixels(passengerPixels(skin), _colors(color)),
        },
    },
    buses: _buses(arrow: false),
    lotBuses: _buses(arrow: true),
    hiddenBuses: {
      for (final skin in BusSkin.values)
        skin: {
          for (final length in const [2, 3])
            length: bakePixels(
              skinBusPixels(skin, length, arrow: true),
              _hiddenColors,
            ),
        },
    },
    padlocks: {
      for (final lock in LockKind.values)
        lock: bakePixels(padlockPixels, lockColors(lock)),
    },
    openPadlocks: {
      for (final lock in LockKind.values)
        lock: bakePixels(openPadlockPixels, lockColors(lock)),
    },
    keys: {
      for (final lock in LockKind.values)
        lock: bakePixels(keyPixels, lockColors(lock)),
    },
    chain: bakePixels(chainPixels, lockColors(LockKind.gold)),
    chainLink: bakePixels(chainLinkPixels, lockColors(LockKind.gold)),
    barrierPosts: {
      for (final lock in LockKind.values)
        lock: bakePixels(barrierPostPixels, barrierColors(lock, open: false)),
    },
    openBarrierPosts: {
      for (final lock in LockKind.values)
        lock: bakePixels(barrierPostPixels, barrierColors(lock, open: true)),
    },
    cards: {
      for (final lock in LockKind.values)
        lock: bakePixels(cardPixels, barrierColors(lock, open: false)),
    },
    scenery: {
      for (final kind in SceneryKind.values)
        kind: [
          for (final frame in _sceneryFrames(kind))
            bakePixels(frame, _sceneryColors(kind)),
        ],
    },
    winterWear: [
      bakePixels(beaniePixels, winterKnits[0]),
      bakePixels(beaniePixels, winterKnits[1]),
      bakePixels(scarfPixels, winterKnits[2]),
      bakePixels(coatPixels, winterKnits[3]),
      bakePixels(santaHatPixels, winterKnits[4]),
    ],
  );

  /// Every skin of every color and length, with the [arrow] on the city
  /// bus's roof when asked.
  static Map<BusSkin, Map<BusColor, Map<int, Image>>> _buses({
    required bool arrow,
  }) => {
    for (final skin in BusSkin.values)
      skin: {
        for (final color in BusColor.values)
          color: {
            for (final length in const [2, 3])
              length: bakePixels(
                skinBusPixels(skin, length, arrow: arrow),
                _colors(color),
              ),
          },
      },
  };

  static List<List<String>> _sceneryFrames(SceneryKind kind) => switch (kind) {
    SceneryKind.tuft => tuftFrames,
    SceneryKind.redFlower ||
    SceneryKind.yellowFlower ||
    SceneryKind.whiteFlower => flowerFrames,
    SceneryKind.bush => const [bushPixels],
    SceneryKind.butterfly => butterflyFrames,
  };

  static Map<String, Color> _sceneryColors(SceneryKind kind) => {
    'k': kind == SceneryKind.butterfly ? spriteOutline : _leafDark,
    'g': _leaf,
    'l': _leafLight,
    'y': spriteHeadlight,
    'p': switch (kind) {
      SceneryKind.redFlower => const Color(0xFFE85A5A),
      SceneryKind.yellowFlower => const Color(0xFFF6C531),
      SceneryKind.butterfly => const Color(0xFFF7A8D0),
      _ => const Color(0xFFF4EFE2),
    },
  };

  static const _leaf = Color(0xFF4E8F5E);
  static const _leafLight = Color(0xFF7DBF6E);
  static const _leafDark = Color(0xFF2B4F38);

  static final Map<String, Color> _hiddenColors = {
    ..._colors(BusColor.red),
    'c': spriteHiddenBody,
    'd': spriteHiddenDark,
    'l': spriteLight(spriteHiddenBody),
  };

  /// Colors of a lock and its key: gold, or silver (roadmap 4.12). The
  /// chain is silver; a silver lock has a darker shackle, to stand out
  /// from its body.
  static Map<String, Color> lockColors(LockKind lock) => {
    'k': spriteOutline,
    'S': const Color(0xFFD6DCE4),
    'X': const Color(0xFF8A93A0),
    ...switch (lock) {
      LockKind.gold => const {
        'L': Color(0xFFFFF1B8),
        'G': Color(0xFFF2C94C),
        'O': Color(0xFFB88A12),
      },
      LockKind.silver => const {
        'S': Color(0xFF8A93A0),
        'X': Color(0xFF5D6470),
        'L': Color(0xFFFFFFFF),
        'G': Color(0xFFD6DCE4),
        'O': Color(0xFF8A93A0),
      },
    },
  };

  /// Colors of a barrier post and its card (roadmap 4.12): the reader and
  /// the card take the gold or silver of [lock]; the light is green once
  /// [open].
  static Map<String, Color> barrierColors(LockKind lock, {required bool open}) {
    final colors = lockColors(lock);
    return {
      'k': spriteOutline,
      'D': const Color(0xFF5D6470),
      'C': colors['G']!,
      'X': const Color(0xFF3A3F47),
      'Q': open ? const Color(0xFF3CCB5A) : const Color(0xFFFF3B30),
      'L': colors['L']!,
      'G': colors['G']!,
      'O': colors['O']!,
    };
  }

  static Map<String, Color> _colors(BusColor color) => {
    'k': spriteOutline,
    'h': spriteHair,
    's': spriteSkin,
    'c': color.fill,
    'd': color.dark,
    'w': spriteGlassShine,
    'a': spriteWhite,
    'g': spriteGlass,
    'y': spriteHeadlight,
    'r': spriteTailLight,
    'l': spriteLight(color.fill),
    'X': spriteGray,
    'S': spriteGrayLight,
  };
}
