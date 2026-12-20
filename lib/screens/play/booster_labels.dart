import 'package:flutter/material.dart';

import '../../engine/commands/booster_kind.dart';

/// Names, icons and help of the boosters (Vietnamese until stage 11 brings
/// the 15 languages).
extension BoosterLabels on BoosterKind {
  String get title => switch (this) {
    BoosterKind.crane => 'Cẩu xe',
    BoosterKind.extraBay => '+1 chỗ đỗ',
    BoosterKind.recolor => 'Xáo màu',
  };

  String get help => switch (this) {
    BoosterKind.crane =>
      'Chọn một xe bất kỳ trong bãi, cẩu thẳng ra trạm. Cần một chỗ đỗ trống.',
    BoosterKind.extraBay =>
      'Trạm có thêm 1 chỗ đỗ tới hết màn. Mỗi màn dùng được 1 lần.',
    BoosterKind.recolor =>
      'Đổi màu các xe trong bãi với nhau (chỉ giữa xe cùng độ dài).',
  };

  IconData get icon => switch (this) {
    BoosterKind.crane => Icons.precision_manufacturing,
    BoosterKind.extraBay => Icons.local_parking,
    BoosterKind.recolor => Icons.shuffle,
  };
}
