import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../core/title_font.dart';
import '../play/play_screen.dart';
import '../play/widgets/coin_label_widget.dart';
import '../settings/settings_screen.dart';
import '../shop/shop_sheet_widget.dart';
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

  static const _background = Color(0xFF2A2F36);
  static const _ink = Color(0xFFF4EFE2);

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  /// Reads the saved level and coins (again after playing or buying).
  Future<void> _refresh() async {
    final progress = await _services.store.progress();
    final inventory = await _services.store.inventory();
    if (!mounted) return;
    setState(() {
      _levelNumber = progress.levelNumber;
      _coins = inventory.coins;
    });
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    await _refresh();
  }

  Future<void> _openShop() async {
    final shop = _services.shop;
    if (shop == null) return;
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => ShopSheetWidget(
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
              Align(
                alignment: Alignment.centerRight,
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: _ink),
                  child: CoinLabelWidget(coins: _coins, size: 20),
                ),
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
    return FilledButton.icon(
      key: const ValueKey('home-play'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(64),
        textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
      ),
      onPressed: levelNumber == null
          ? null
          : () => _open(PlayScreen(services: _services)),
      icon: const Icon(Icons.play_arrow_rounded, size: 32),
      label: Text(context.l10n.homePlay(levelNumber ?? 1)),
    );
  }

  Widget _menu(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _menuButton(Icons.storefront, l10n.shopTitle, _openShop),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _menuButton(
            Icons.settings,
            l10n.settingsTitle,
            () => _open(SettingsScreen(services: _services)),
          ),
        ),
      ],
    );
  }

  Widget _menuButton(IconData icon, String label, VoidCallback onPressed) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: _ink,
        side: const BorderSide(color: Color(0xFF5B626B), width: 2),
        minimumSize: const Size.fromHeight(52),
      ),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
  }
}
