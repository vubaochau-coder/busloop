import 'package:flutter/foundation.dart';

import 'ad_service.dart';

/// No ads.
class NoAdService extends AdService {
  NoAdService();

  static final _off = ValueNotifier(false);

  @override
  bool get isEnabled => false;

  @override
  bool isReady(AdPlacement placement) => false;

  @override
  ValueListenable<bool> get privacyOptionsRequired => _off;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> showRewarded(AdPlacement placement) async => false;

  @override
  Future<void> onLevelCompleteExit(int levelNumber) async {}

  @override
  Future<void> showPrivacyOptions() async {}
}
