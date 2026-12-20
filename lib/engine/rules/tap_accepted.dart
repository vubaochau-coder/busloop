part of 'tap_result.dart';

/// The bus went to the station; [events] lists everything that followed.
final class TapAccepted extends TapResult {
  const TapAccepted(this.events);

  final List<BoardEvent> events;
}
