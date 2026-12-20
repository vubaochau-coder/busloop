part of '../ad_events.dart';

/// Revenue of one impression (impression-level revenue).
class AdPaid extends AdEvent {
  const AdPaid({
    required super.format,
    super.placement,
    super.adSource,
    required this.valueMicros,
    required this.currencyCode,
    required this.precision,
  });

  /// Value in micros (1,000,000 = one unit of currency).
  final double valueMicros;
  final String currencyCode;

  /// unknown / estimated / publisherProvided / precise.
  final String precision;
}
