import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app_services.dart';
import '../../audio/game_sound.dart';
import '../../audio/sound_player.dart';
import '../../core/l10n_ext.dart';
import '../../economy/coin_shop.dart';
import '../../economy/daily_rewards.dart';
import '../../engine/commands/booster_kind.dart';
import '../../game/ambience/ambience.dart';
import '../../settings/scene_choice.dart';
import '../play/play_screen.dart';
import '../settings/settings_sheet_widget.dart';
import '../shop/premium_sheet_widget.dart';
import '../shop/shop_rewards.dart';
import '../shop/shop_screen.dart';
import '../challenge/challenge_screen.dart';
import 'widgets/daily_reward_sheet_widget.dart';
import 'widgets/home_clock_widget.dart';
import 'widgets/home_lawn_painter.dart';
import 'widgets/home_logo_widget.dart';
import 'widgets/home_menu_widget.dart';
import 'widgets/home_play_row_widget.dart';
import 'widgets/home_scene_painter.dart';
import 'widgets/home_top_bar_widget.dart';

/// The home screen (roadmap 5): the pixel logo in the sky over the game's
/// terminal, passengers waiting and buses driving by, then on the lawn a
/// big "Play · Level N" button, the shop and the settings.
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

  /// The coins label, where daily reward coins fly to.
  final GlobalKey _walletKey = GlobalKey();
  late final SoundPlayer _sounds = SoundPlayer(
    volume: () => _services.settings.state.soundLevel,
    engine: _services.sound,
  );

  /// The time of day and weather of the picture, read again on return
  /// from another screen or the settings (roadmap 6.2).
  late Ambience _ambience = _sceneNow();

  /// Today's daily reward is still to claim; `null` before level 1 is won
  /// (no daily reward button yet).
  bool? _dailyReady;

  /// A weekly deal of the coin shop is still to buy (red dot on the shop),
  /// once the first booster is unlocked.
  bool _weeklyReady = false;

  /// Today's daily challenge is still to solve; `null` while locked.
  bool? _challengeDot;

  /// The lawn behind the buttons, also under the system navigation bar.
  static const _lawn = Color(0xFF3D6B4F);

  /// Room kept for the buttons on the lawn when sizing the picture.
  static const double _buttonsHeight = 200;

  @override
  void dispose() {
    unawaited(_sceneChanges.cancel());
    unawaited(_shopChanges?.cancel());
    super.dispose();
  }

  Ambience _sceneNow() => _services.settings.state.ambienceAt(DateTime.now());

  /// Redraws the picture when the scenery setting changes.
  late final StreamSubscription<void> _sceneChanges;

  @override
  void initState() {
    super.initState();
    _sceneChanges = _services.settings.stream.listen(
      (_) => setState(() => _ambience = _sceneNow()),
    );
    _shopChanges = _services.shop?.stream.listen((_) => _refresh());
    _refresh();
    _offerDailyReward();
  }

  /// Shows the VIP badge and adds what is bought (packs, Premium coins).
  StreamSubscription<void>? _shopChanges;
  bool get _vip => _services.shop?.state.premium.adsRemoved ?? false;

  void _showPremium() {
    final shop = _services.shop;
    if (shop == null) return;
    PremiumSheetWidget.show(context, shop, _services.economy.premiumCoins);
  }

  /// Reads the saved level and coins (again after playing or buying),
  /// adding what was bought in the Play Store first (with a ding only when
  /// the home screen is the one on view).
  Future<void> _refresh() async {
    final bought = await ShopRewards.claim(_services);
    if (bought > 0 && mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
      _sounds.play(GameSound.coin);
    }
    final progress = await _services.store.progress();
    final inventory = await _services.wallet.load();
    final daily = await DailyRewards(
      store: _services.store,
      wallet: _services.wallet,
      economy: _services.economy,
    ).round();
    final weekly =
        _services.economy.isUnlocked(BoosterKind.crane, progress.levelNumber) &&
        await CoinShop(
          store: _services.store,
          wallet: _services.wallet,
          economy: _services.economy,
        ).weeklyOpen();
    final challenges = _services.challenges;
    final challenge = await challenges.isOpen()
        ? (await challenges.thisMonth()).todayOpen
        : null;
    if (!mounted) return;
    setState(() {
      _challengeDot = challenge;
      _weeklyReady = weekly;
      _levelNumber = progress.levelNumber;
      _coins = inventory.coins;
      _dailyReady = daily?.canClaim;
      _ambience = _sceneNow();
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
    await DailyRewardSheetWidget.offer(
      context,
      _services,
      always: always,
      walletKey: _walletKey,
      onCoinsLanded: _coinsLanded,
    );
    await _refresh();
  }

  /// Daily reward coins reached the wallet: count them in.
  void _coinsLanded(int coins) {
    if (!mounted) return;
    _sounds.play(GameSound.coin);
    setState(() => _coins += coins);
  }

  Future<void> _openShop() => _open(ShopScreen(services: _services));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _lawn,
      body: HomeClockWidget(
        builder: (context, clock) => LayoutBuilder(
          builder: (context, box) {
            final unit = _unit(context, box);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _scene(context, unit, clock)),
                CustomPaint(
                  painter: HomeLawnPainter(
                    unit: unit,
                    clock: clock,
                    ambience: _ambience,
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, 6 * unit + 14, 24, 20),
                      child: _buttons(context),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// One sprite pixel of the picture: the width holds 96, and the terminal
  /// and road take at most about half of the room over the buttons; whole
  /// device pixels, so that the art stays sharp.
  double _unit(BuildContext context, BoxConstraints box) {
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final room = box.maxHeight - _buttonsHeight;
    final fit = math.min(
      box.maxWidth / 96,
      room * 0.55 / HomeScenePainter.groundHeight,
    );
    return math.max(1, (fit * ratio).floorToDouble()) / ratio;
  }

  /// The picture, with the coins and the logo in its sky.
  Widget _scene(
    BuildContext context,
    double unit,
    ValueListenable<double> clock,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: HomeScenePainter(
            unit: unit,
            clock: clock,
            ambience: _ambience,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(
            bottom: HomeScenePainter.groundHeight * unit,
          ),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeTopBarWidget(
                  dailyReady: _dailyReady,
                  onDaily: () => _offerDailyReward(always: true),
                  vip: _vip,
                  onVip: _showPremium,
                  walletKey: _walletKey,
                  coins: _coins,
                ),
                Expanded(child: _logo(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _logo(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: HomeLogoWidget(label: context.l10n.appTitle),
        ),
      ),
    );
  }

  Widget _buttons(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomePlayRowWidget(
          levelNumber: _levelNumber,
          onPlay: () => _open(PlayScreen(services: _services)),
          challengeDot: _challengeDot,
          challengeLevel: _services.economy.challengeLevel,
          onChallenge: () => _open(ChallengeScreen(services: _services)),
        ),
        const SizedBox(height: 12),
        HomeMenuWidget(
          shopBadge: _weeklyReady,
          onShop: _openShop,
          onSettings: () => SettingsSheetWidget.show(context, _services),
        ),
      ],
    );
  }
}
