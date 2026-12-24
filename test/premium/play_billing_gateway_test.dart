import 'dart:async';

import 'package:busloop/premium/play_billing_gateway.dart';
import 'package:busloop/premium/purchase_outcome.dart';
import 'package:busloop/premium/store_purchase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
// Comes with in_app_purchase, which does not export this type.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart'
    show InAppPurchasePlatformAddition;

GooglePlayPurchaseDetails _bought(String id, {bool acknowledged = false}) =>
    GooglePlayPurchaseDetails.fromPurchase(
      PurchaseWrapper(
        orderId: 'order',
        packageName: 'app',
        purchaseTime: 0,
        purchaseToken: 'token-$id',
        signature: '',
        products: [id],
        isAutoRenewing: false,
        originalJson: '',
        isAcknowledged: acknowledged,
        purchaseState: PurchaseStateWrapper.purchased,
      ),
    ).single;

class _Android implements InAppPurchaseAndroidPlatformAddition {
  final consumed = <String>[];
  List<GooglePlayPurchaseDetails> past = [];
  BillingResponse answer = BillingResponse.ok;

  @override
  Future<BillingResultWrapper> consumePurchase(PurchaseDetails purchase) async {
    consumed.add(purchase.productID);
    return BillingResultWrapper(responseCode: answer);
  }

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases({
    String? applicationUserName,
  }) async => QueryPurchaseDetailsResponse(pastPurchases: past);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Iap implements InAppPurchase {
  final android = _Android();
  final purchases = StreamController<List<PurchaseDetails>>.broadcast();
  final completed = <String>[];
  bool? autoConsume;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => purchases.stream;

  @override
  T getPlatformAddition<T extends InAppPurchasePlatformAddition?>() =>
      android as T;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(
        notFoundIDs: [],
        productDetails: [
          for (final id in ids)
            ProductDetails(
              id: id,
              title: id,
              description: '',
              price: '1',
              rawPrice: 1,
              currencyCode: 'VND',
            ),
        ],
      );

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    this.autoConsume = autoConsume;
    purchases.add([_bought(purchaseParam.productDetails.id)]);
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      completed.add(purchase.productID);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Iap iap;
  late PlayBillingGateway gateway;
  late List<StorePurchase> seen;

  setUp(() {
    iap = _Iap();
    gateway = PlayBillingGateway(iap: iap);
    seen = [];
    gateway.purchased.listen(seen.add);
  });

  tearDown(() => gateway.dispose());

  test('a pack is consumed by finish only, never by the plugin', () async {
    expect(
      await gateway.buy('booster_pack', consumable: true),
      PurchaseOutcome.purchased,
    );
    await Future<void>.delayed(Duration.zero);
    expect(iap.autoConsume, isFalse);
    expect(seen.single.token, 'token-booster_pack');
    expect(iap.android.consumed, isEmpty);
    expect(iap.completed, isEmpty);
    await gateway.finish(seen.single, consumable: true);
    expect(iap.android.consumed, ['booster_pack']);
  });

  test('asking what is owned closes nothing', () async {
    iap.android.past = [
      _bought('booster_pack'),
      _bought('remove_ads', acknowledged: true),
    ];
    final owned = (await gateway.ownedPurchases())!;
    expect(owned.map((p) => p.finished), [false, true]);
    expect(iap.completed, isEmpty);
    expect(iap.android.consumed, isEmpty);
  });

  test('a purchase that is not consumable is acknowledged once', () async {
    iap.android.past = [_bought('remove_ads')];
    final purchase = (await gateway.ownedPurchases())!.single;
    await gateway.finish(purchase, consumable: false);
    expect(iap.completed, ['remove_ads']);
    iap.android.past = [_bought('remove_ads', acknowledged: true)];
    final again = (await gateway.ownedPurchases())!.single;
    await gateway.finish(again, consumable: false);
    expect(iap.completed, ['remove_ads']);
  });

  test('a failed consume is reported and can be tried again', () async {
    iap.android
      ..past = [_bought('booster_pack')]
      ..answer = BillingResponse.serviceUnavailable;
    final purchase = (await gateway.ownedPurchases())!.single;
    await expectLater(
      gateway.finish(purchase, consumable: true),
      throwsStateError,
    );
    iap.android.answer = BillingResponse.ok;
    await gateway.finish(purchase, consumable: true);
    expect(iap.android.consumed, hasLength(2));
  });
}
