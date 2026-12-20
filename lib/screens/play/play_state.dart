import 'package:equatable/equatable.dart';

import '../../data/inventory.dart';
import '../../data/settings.dart';
import '../../engine/legacy/commands/booster_kind.dart';

/// Where the player is in a level.
enum PlayPhase { loading, playing, won, jammed }

/// What the play screen shows around the arena (roadmap 5).
final class PlayState extends Equatable {
  const PlayState({
    this.phase = PlayPhase.loading,
    this.levelNumber = 1,
    this.inventory = const Inventory(),
    this.settings = const Settings(),
    this.adReviveUsed = false,
    this.winCoins = 0,
    this.coinsDoubled = false,
    this.unlocked,
  });

  final PlayPhase phase;

  /// The level shown. After a win it is still the level just won, until
  /// the player goes on (the saved progress already points to the next).
  final int levelNumber;
  final Inventory inventory;

  /// Speed, sound and vibration.
  final Settings settings;

  /// 1 or 2 (roadmap 4.8).
  int get speed => settings.speed;

  /// Whether this level's revive by ad was used (later ones cost coins).
  final bool adReviveUsed;

  /// Coins earned by the last win.
  final int winCoins;

  /// Whether the last win's coins were doubled by an ad.
  final bool coinsDoubled;

  /// A booster unlocked by reaching this level, to announce once.
  final BoosterKind? unlocked;

  PlayState copyWith({
    PlayPhase? phase,
    int? levelNumber,
    Inventory? inventory,
    Settings? settings,
    bool? adReviveUsed,
    int? winCoins,
    bool? coinsDoubled,
    BoosterKind? Function()? unlocked,
  }) => PlayState(
    phase: phase ?? this.phase,
    levelNumber: levelNumber ?? this.levelNumber,
    inventory: inventory ?? this.inventory,
    settings: settings ?? this.settings,
    adReviveUsed: adReviveUsed ?? this.adReviveUsed,
    winCoins: winCoins ?? this.winCoins,
    coinsDoubled: coinsDoubled ?? this.coinsDoubled,
    unlocked: unlocked != null ? unlocked() : this.unlocked,
  );

  @override
  List<Object?> get props => [
    phase,
    levelNumber,
    inventory,
    settings,
    adReviveUsed,
    winCoins,
    coinsDoubled,
    unlocked,
  ];
}
