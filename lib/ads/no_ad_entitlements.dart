import 'ad_entitlements.dart';

class NoAdEntitlements implements AdEntitlements {
  const NoAdEntitlements();

  @override
  bool get adsRemoved => false;
}
