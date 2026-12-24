import 'package:equatable/equatable.dart';

import '../../data/inventory.dart';
import '../../data/mechanic.dart';
import '../../economy/challenge_day.dart';
import '../../engine/commands/booster_kind.dart';

/// Where the player is in a level.
enum PlayPhase { loading, playing, won, jammed }

/// What the play screen shows around the arena (roadmap 5).
final class PlayState extends Equatable {
  const PlayState({
    this.phase = PlayPhase.loading,
    this.levelNumber = 1,
    this.inventory = const Inventory(),
    this.adReviveUsed = false,
    this.winCoins = 0,
    this.coinsDoubled = false,
    this.unlocked,
    this.mechanic,
    this.challenge,
  });

  final PlayPhase phase;

  /// The level shown. After a win it is still the level just won, until
  /// the player goes on (the saved progress already points to the next).
  final int levelNumber;
  final Inventory inventory;

  /// Whether this level's revive by ad was used (later ones cost coins).
  final bool adReviveUsed;

  /// Coins earned by the last win.
  final int winCoins;

  /// Whether the last win's coins were doubled by an ad.
  final bool coinsDoubled;

  /// A booster unlocked by reaching this level, to announce once.
  final BoosterKind? unlocked;

  /// A mechanic met for the first time in this level, to explain once
  /// (roadmap 4.9), after the [unlocked] booster.
  final Mechanic? mechanic;

  /// Whether a card over the level waits to be read: the game waits too.
  bool get introducing => unlocked != null || mechanic != null;

  /// The daily challenge day played; `null` in the main run of levels.
  final ChallengeDay? challenge;

  PlayState copyWith({
    PlayPhase? phase,
    int? levelNumber,
    Inventory? inventory,
    bool? adReviveUsed,
    int? winCoins,
    bool? coinsDoubled,
    BoosterKind? Function()? unlocked,
    Mechanic? Function()? mechanic,
  }) => PlayState(
    phase: phase ?? this.phase,
    levelNumber: levelNumber ?? this.levelNumber,
    inventory: inventory ?? this.inventory,
    adReviveUsed: adReviveUsed ?? this.adReviveUsed,
    winCoins: winCoins ?? this.winCoins,
    coinsDoubled: coinsDoubled ?? this.coinsDoubled,
    unlocked: unlocked != null ? unlocked() : this.unlocked,
    mechanic: mechanic != null ? mechanic() : this.mechanic,
    challenge: challenge,
  );

  @override
  List<Object?> get props => [
    phase,
    levelNumber,
    inventory,
    adReviveUsed,
    winCoins,
    coinsDoubled,
    unlocked,
    mechanic,
    challenge,
  ];
}
