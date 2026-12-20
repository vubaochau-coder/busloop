import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../ad_event_sink.dart';
import '../../ad_events.dart';
import '../../ad_placement.dart';
import '../ad_show_result.dart';
import '../full_screen_ad_slot.dart';
import '../retry_backoff.dart';

/// Shared part of the AdMob full-screen slots: keeps one loaded ad, shows it
/// then loads the next, reports events and revenue.
abstract class AdMobSlot<T extends AdWithoutView> implements FullScreenAdSlot {
  AdMobSlot({required this.unitId, required this.events});

  final String unitId;
  final AdEventSink events;

  final _ready = ValueNotifier(false);
  final _retry = RetryBackoff();
  T? _ad;
  bool _loading = false;
  bool _disposed = false;

  @override
  ValueListenable<bool> get ready => _ready;

  /// Calls AdMob's load API for this format.
  void loadAd(void Function(T ad) onLoaded, void Function(LoadAdError) onFail);

  /// Calls the show API; [onReward] only matters for rewarded ads.
  void showAd(T ad, VoidCallback onReward);

  void setCallback(T ad, FullScreenContentCallback<T> callback);

  @override
  void load() {
    if (_disposed || _ad != null || _loading) return;
    _loading = true;
    loadAd(
      (ad) {
        _loading = false;
        if (_disposed) {
          ad.dispose();
          return;
        }
        _retry.reset();
        _ad = ad;
        _ready.value = true;
        events.onEvent(AdLoaded(format: format, adSource: _source(ad)));
      },
      (error) {
        _loading = false;
        events.onEvent(AdLoadFailed(format: format, message: error.message));
        if (!_disposed) _retry.schedule(load);
      },
    );
  }

  @override
  Future<AdShowResult> show(AdPlacement placement) async {
    final ad = _ad;
    if (ad == null) {
      load();
      return AdShowResult.notShown;
    }
    _ad = null;
    _ready.value = false;

    final closed = Completer<void>();
    var shown = false;
    var rewarded = false;
    final source = _source(ad);
    ad.onPaidEvent = (_, valueMicros, precision, currencyCode) =>
        events.onEvent(
          AdPaid(
            format: format,
            placement: placement,
            adSource: source,
            valueMicros: valueMicros,
            currencyCode: currencyCode,
            precision: precision.name,
          ),
        );
    setCallback(
      ad,
      _callback(placement, source, closed, onShown: () => shown = true),
    );
    showAd(ad, () {
      rewarded = true;
      events.onEvent(
        AdRewardEarned(format: format, placement: placement, adSource: source),
      );
    });

    await closed.future;
    load();
    return AdShowResult(shown: shown, rewarded: rewarded);
  }

  /// Reports show / failure events, disposes the ad and completes [closed]
  /// once it is gone.
  FullScreenContentCallback<T> _callback(
    AdPlacement placement,
    String? source,
    Completer<void> closed, {
    required VoidCallback onShown,
  }) {
    void close(T ad) {
      ad.dispose();
      if (!closed.isCompleted) closed.complete();
    }

    return FullScreenContentCallback<T>(
      onAdShowedFullScreenContent: (_) {
        onShown();
        events.onEvent(
          AdShown(format: format, placement: placement, adSource: source),
        );
      },
      onAdDismissedFullScreenContent: close,
      onAdFailedToShowFullScreenContent: (ad, error) {
        events.onEvent(
          AdShowFailed(
            format: format,
            placement: placement,
            message: error.message,
          ),
        );
        close(ad);
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _retry.dispose();
    _ad?.dispose();
    _ad = null;
  }

  static String? _source(Ad ad) =>
      ad.responseInfo?.loadedAdapterResponseInfo?.adSourceName;
}
