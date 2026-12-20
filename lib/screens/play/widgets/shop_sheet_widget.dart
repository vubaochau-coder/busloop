import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../ads/ad_service.dart';
import '../../../economy/economy_config.dart';
import '../../../premium/purchase_outcome.dart';
import '../../../premium/shop_cubit.dart';
import '../../../premium/shop_state.dart';

/// The shop (roadmap 10): the booster pack, the "no ads" pack and, where
/// consent rules apply, the ad privacy choices.
class ShopSheetWidget extends StatelessWidget {
  const ShopSheetWidget({
    super.key,
    required this.shop,
    required this.ads,
    required this.economy,
  });

  final ShopCubit shop;
  final AdService ads;
  final EconomyConfig economy;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: BlocBuilder<ShopCubit, ShopState>(
          bloc: shop,
          builder: (context, state) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Cửa hàng', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (!state.available)
                const Text('Cửa hàng chưa sẵn sàng trên máy này.'),
              _offer(
                context,
                state,
                title: 'Gói booster',
                detail:
                    '${economy.packBoosters} mỗi loại booster '
                    '+ ${economy.packCoins} xu',
                price: state.boosterPackPrice,
                productId: ShopCubit.boosterPackId,
              ),
              _offer(
                context,
                state,
                title: 'Bỏ quảng cáo',
                detail: 'Không còn quảng cáo xen giữa các màn',
                price: state.premium.adsRemoved ? null : state.removeAdsPrice,
                productId: ShopCubit.removeAdsId,
                owned: state.premium.adsRemoved,
              ),
              _privacy(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _offer(
    BuildContext context,
    ShopState state, {
    required String title,
    required String detail,
    required String? price,
    required String productId,
    bool owned = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(detail),
      trailing: owned
          ? const Text('Đã mua')
          : FilledButton(
              onPressed: price == null || state.busy
                  ? null
                  : () => _buy(context, productId),
              child: Text(price ?? '…'),
            ),
    );
  }

  Widget _privacy() {
    return ValueListenableBuilder(
      valueListenable: ads.privacyOptionsRequired,
      builder: (context, required, _) => required
          ? TextButton(
              onPressed: ads.showPrivacyOptions,
              child: const Text('Quyền riêng tư quảng cáo'),
            )
          : const SizedBox.shrink(),
    );
  }

  Future<void> _buy(BuildContext context, String productId) async {
    final messenger = ScaffoldMessenger.of(context);
    final outcome = await shop.buy(productId);
    final text = switch (outcome) {
      PurchaseOutcome.purchased => 'Cảm ơn bạn đã ủng hộ!',
      PurchaseOutcome.pending => 'Đang chờ thanh toán, xong sẽ tự nhận.',
      PurchaseOutcome.cancelled => null,
      PurchaseOutcome.failed => 'Mua chưa thành công, thử lại sau.',
      PurchaseOutcome.unavailable => 'Cửa hàng chưa sẵn sàng.',
    };
    if (text != null) messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}
