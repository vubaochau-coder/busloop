import 'package:flutter/material.dart';

import '../../engine/legacy/commands/booster_kind.dart';

/// Names, icons and help of the boosters (Vietnamese until stage 8 brings
/// the 15 languages).
extension BoosterLabels on BoosterKind {
  String get title => switch (this) {
    BoosterKind.clearCurb => 'Hốt hàng đáy',
    BoosterKind.extraLoopPlace => '+1 xe vòng',
    BoosterKind.shuffleLanes => 'Xáo làn',
  };

  String get help => switch (this) {
    BoosterKind.clearCurb =>
      'Chở hết khách đang đứng sát lề đi, các cột tụt xuống một hàng.',
    BoosterKind.extraLoopPlace =>
      'Vòng chứa thêm 1 xe cho tới hết màn. Mỗi màn dùng được 1 lần.',
    BoosterKind.shuffleLanes => 'Xáo lại các xe đang chờ trong bến.',
  };

  IconData get icon => switch (this) {
    BoosterKind.clearCurb => Icons.local_shipping,
    BoosterKind.extraLoopPlace => Icons.add_road,
    BoosterKind.shuffleLanes => Icons.shuffle,
  };
}
