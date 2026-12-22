import 'package:flutter/foundation.dart';

import 'ad_config.dart';
import 'ad_entitlements.dart';
import 'ad_event_sink.dart';
import 'ad_service.dart';
import 'debug_ad_event_sink.dart';
import 'interstitial_policy.dart';
import 'network/ad_network.dart';
import 'network/ad_show_result.dart';
import 'network/full_screen_ad_slot.dart';
import 'no_ad_entitlements.dart';

/// Runs the ads: asks for consent, keeps one preloaded slot per format,
/// applies the frequency cap and reports events. Knows no specific network:
/// everything AdMob-specific lives behind [AdNetwork].
///
/// Before an interstitial it checks, in order: the "no ads" pack
/// ([AdEntitlements]), the frequency cap ([InterstitialPolicy]), and whether
/// one is loaded. A rewarded ad only needs to be loaded.
class AdManager extends AdService {
  AdManager({
    required AdNetwork network,
    required AdConfig config,
    AdEventSink events = const DebugAdEventSink(),
    AdEntitlements entitlements = const NoAdEntitlements(),
    InterstitialPolicy? policy,
  }) : _network = network,
       _config = config,
       _events = events,
       _entitlements = entitlements,
       _policy = policy ?? InterstitialPolicy(config: config.interstitial);

  final AdNetwork _network;
  final AdConfig _config;
  final AdEventSink _events;
  final AdEntitlements _entitlements;
  final InterstitialPolicy _policy;

  final _privacyOptionsRequired = ValueNotifier(false);
  final Map<AdFormat, FullScreenAdSlot> _slots = {};
  bool _started = false;
  final _showingFullScreen = ValueNotifier(false);

  @override
  bool get isEnabled => true;

  @override
  ValueListenable<bool> get showingFullScreen => _showingFullScreen;

  @override
  bool isReady(AdPlacement placement) =>
      _slots[placement.format]?.ready.value ?? false;

  @override
  ValueListenable<bool> get privacyOptionsRequired => _privacyOptionsRequired;

  @override
  Future<void> initialize() async {
    await _network.consent.gather();
    await _refreshPrivacyStatus();
    await _startIfAllowed();
  }

  Future<void> _refreshPrivacyStatus() async {
    _privacyOptionsRequired.value = await _network.consent
        .privacyOptionsRequired();
  }

  Future<void> _startIfAllowed() async {
    if (_started) return;
    if (!await _network.consent.canRequestAds()) return;
    _started = true;
    await _network.initialize();
    for (final entry in _config.unitIds.entries) {
      _slots[entry.key] = _network.createSlot(
        format: entry.key,
        unitId: entry.value,
        events: _events,
      )..load();
    }
  }

  @override
  Future<void> showPrivacyOptions() async {
    await _network.consent.showPrivacyOptions();
    await _refreshPrivacyStatus();
    await _startIfAllowed();
  }

  @override
  Future<bool> showRewarded(AdPlacement placement) async {
    assert(placement.format == AdFormat.rewarded);
    final result = await _show(placement);
    return result.rewarded;
  }

  @override
  Future<void> onLevelCompleteExit(int levelNumber) async {
    if (_entitlements.adsRemoved) return;
    if (!_policy.shouldShowAfterWin(levelNumber)) return;
    await _show(AdPlacement.levelComplete);
  }

  Future<AdShowResult> _show(AdPlacement placement) async {
    final slot = _slots[placement.format];
    if (slot == null || _showingFullScreen.value) return AdShowResult.notShown;
    _showingFullScreen.value = true;
    try {
      final result = await slot.show(placement);
      // Only interstitials restart the interval; rewarded ads (chosen by
      // the player) do not.
      if (result.shown && placement.format == AdFormat.interstitial) {
        _policy.recordInterstitialShown();
      }
      return result;
    } finally {
      _showingFullScreen.value = false;
    }
  }
}
