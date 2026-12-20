part of '../ad_events.dart';

class AdRewardEarned extends AdEvent {
  const AdRewardEarned({
    required super.format,
    super.placement,
    super.adSource,
  });
}
