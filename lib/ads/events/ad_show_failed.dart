part of '../ad_events.dart';

class AdShowFailed extends AdEvent {
  const AdShowFailed({
    required super.format,
    super.placement,
    required this.message,
  });
  final String message;
}
