import 'dart:ui';

import 'scenery_kind.dart';

/// One plant or animal of the scenery (roadmap 6.2): [foot] is the middle
/// of its bottom row, [pixel] the size of one sprite pixel, [phase] keeps
/// it from swaying in step with its neighbors. A butterfly flies around
/// inside [roam].
final class ScenerySpot {
  const ScenerySpot({
    required this.kind,
    required this.foot,
    required this.pixel,
    required this.phase,
    this.roam,
  });

  final SceneryKind kind;
  final Offset foot;
  final double pixel;
  final double phase;
  final Rect? roam;
}
