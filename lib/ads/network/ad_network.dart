import '../ad_event_sink.dart';
import '../ad_placement.dart';
import 'consent_gate.dart';
import 'full_screen_ad_slot.dart';

/// One ad network or mediation platform (AdMob today). Switching platform
/// means writing a new [AdNetwork]; the rest of the game stays the same.
abstract class AdNetwork {
  /// Asks for consent (GDPR...) the platform's way.
  ConsentGate get consent;

  /// Starts the SDK (only when [ConsentGate.canRequestAds]).
  Future<void> initialize();

  /// A full-screen ad slot for [format] using unit [unitId].
  FullScreenAdSlot createSlot({
    required AdFormat format,
    required String unitId,
    required AdEventSink events,
  });
}
