part of '../ad_events.dart';

class AdLoadFailed extends AdEvent {
  const AdLoadFailed({required super.format, required this.message});
  final String message;
}
