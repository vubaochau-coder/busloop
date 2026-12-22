import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../core/title_font.dart';
import '../../economy/daily_rewards.dart';
import '../play/play_screen.dart';
import '../play/widgets/coin_label_widget.dart';
import '../settings/settings_screen.dart';
import '../shop/shop_sheet_widget.dart';
import '../../widgets/pixel_button_variant.dart';
import '../../widgets/pixel_button_widget.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_widget.dart';
import '../../widgets/pixel_sheet_widget.dart';
import 'widgets/daily_reward_button_widget.dart';
import 'widgets/daily_reward_sheet_widget.dart';
import 'widgets/home_scene_painter.dart';

/// The home screen (roadmap 5): the game name, a small jammed lot, a big
/// "Play · Level N" button, then the shop and the settings.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppServices get _services => widget.services;
  int? _levelNumber;
  int _coins = 0;

  /// Today's daily reward is still to claim; `null` before level 1 is won
  /// (no daily reward button yet).
  bool? _dailyReady;

  static const _background = Color(0xFF2A2F36);
  static const _ink = Color(0xFFF4EFE2);

  @override
  void initState() {
    super.initState();
    _refresh();
    _offerDailyReward();
  }

  /// Reads the saved level and coins (again after playing or buying).
  Future<void> _refresh() async {
    final progress = await _services.store.progress();
    final inventory = await _services.store.inventory();
    final daily = await DailyRewards(
      store: _services.store,
      economy: _services.economy,
    ).round();
    if (!mounted) return;
    setState(() {
      _levelNumber = progress.levelNumber;
      _coins = inventory.coins;
      _dailyReady = daily?.canClaim;
    });
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    await _refresh();
    await _offerDailyReward();
  }

  /// The daily reward (roadmap 10): by itself when today's prize is not
  /// claimed yet, or [always] from its button.
  Future<void> _offerDailyReward({bool always = false}) async {
    if (!mounted) return;
    await DailyRewardSheetWidget.offer(context, _services, always: always);
    await _refresh();
  }

  Future<void> _openShop() async {
    final shop = _services.shop;
    if (shop == null) return;
    await PixelSheetWidget.show<void>(
      context,
      (_) => ShopSheetWidget(
        shop: shop,
        ads: _services.ads,
        economy: _services.economy,
      ),
    );
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (_dailyReady case final ready?)
                    DailyRewardButtonWidget(
                      ready: ready,
                      onPressed: () => _offerDailyReward(always: true),
                    ),
                  const Spacer(),
                  DefaultTextStyle.merge(
                    style: const TextStyle(color: _ink),
                    child: CoinLabelWidget(coins: _coins, size: 20),
                  ),
                ],
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _title(context),
                    const SizedBox(height: 24),
                    const Flexible(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: CustomPaint(painter: HomeScenePainter()),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _play(context),
              const SizedBox(height: 12),
              _menu(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(BuildContext context) {
    return Text(
      context.l10n.appTitle,
      textAlign: TextAlign.center,
      // The name is Latin in every language: always the pixel font.
      style: const TextStyle(
        fontFamily: TitleFont.family,
        color: Color(0xFFF2C94C),
        fontSize: 60,
        fontWeight: FontWeight.w700,
        height: 1,
        shadows: [Shadow(color: Color(0xFF8A5A00), offset: Offset(0, 4))],
      ),
    );
  }

  Widget _play(BuildContext context) {
    final levelNumber = _levelNumber;
    return PixelButtonWidget(
      key: const ValueKey('home-play'),
      height: 68,
      fontSize: 22,
      icon: const Icon(Icons.play_arrow_rounded),
      onPressed: levelNumber == null
          ? null
          : () => _open(PlayScreen(services: _services)),
      label: context.l10n.homePlay(levelNumber ?? 1),
    );
  }

  Widget _menu(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(child: _menuButton(PixelIcon.shop, l10n.shopTitle, _openShop)),
        const SizedBox(width: 12),
        Expanded(
          child: _menuButton(
            PixelIcon.settings,
            l10n.settingsTitle,
            () => _open(SettingsScreen(services: _services)),
          ),
        ),
      ],
    );
  }

  Widget _menuButton(PixelIcon icon, String label, VoidCallback onPressed) {
    return PixelButtonWidget(
      variant: PixelButtonVariant.neutral,
      icon: PixelIconWidget(icon),
      label: label,
      onPressed: onPressed,
    );
  }
}
