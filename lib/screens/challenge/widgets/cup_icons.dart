import '../../../economy/challenge_cup.dart';
import '../../../widgets/pixel_icon.dart';

/// The pixel icon of each [ChallengeCup].
abstract final class CupIcons {
  static PixelIcon of(ChallengeCup cup) => switch (cup) {
    ChallengeCup.gold => PixelIcon.trophyGold,
    ChallengeCup.silver => PixelIcon.trophySilver,
    ChallengeCup.bronze => PixelIcon.trophyBronze,
    ChallengeCup.none => PixelIcon.trophyNone,
  };
}
