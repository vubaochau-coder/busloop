/// Purchases that affect ads (the "no ads" pack, `PremiumCubit`).
abstract class AdEntitlements {
  /// The pack was bought: no interstitials. Rewarded ads stay, since the
  /// player chooses to watch them.
  bool get adsRemoved;
}
