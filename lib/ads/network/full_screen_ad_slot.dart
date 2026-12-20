import 'package:flutter/foundation.dart';

import '../ad_placement.dart';
import 'ad_show_result.dart';

/// Keeps one loaded full-screen ad: loads the next one after showing, and
/// retries (with backoff) when loading fails.
abstract class FullScreenAdSlot {
  AdFormat get format;

  ValueListenable<bool> get ready;

  void load();

  /// Shows the loaded ad for [placement] and waits until it closes.
  Future<AdShowResult> show(AdPlacement placement);

  void dispose();
}
