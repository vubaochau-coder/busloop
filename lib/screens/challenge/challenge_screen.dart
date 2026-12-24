import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app_services.dart';
import '../../core/l10n_ext.dart';
import '../../core/title_font.dart';
import '../../economy/challenge_day.dart';
import '../../economy/challenge_month.dart';
import '../../widgets/pixel_frame_painter.dart';
import '../../widgets/pixel_icon.dart';
import '../../widgets/pixel_icon_button_widget.dart';
import '../../widgets/pixel_loading_widget.dart';
import '../../widgets/pixel_palette.dart';
import '../play/play_screen.dart';
import 'challenge_pop.dart';
import 'cups_screen.dart';
import 'widgets/challenge_cup_bar_widget.dart';
import 'widgets/challenge_grid_widget.dart';
import 'widgets/challenge_legend_widget.dart';
import 'widgets/challenge_play_button_widget.dart';

/// The daily challenge (roadmap 9): this month's calendar, a star on every
/// day solved, and a Play button for today, or for the last missed day
/// before it. Back from a win, the day solved turns into a star and the
/// ring moves on to the next day to play.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key, required this.services});

  final AppServices services;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen>
    with TickerProviderStateMixin {
  AppServices get _services => widget.services;
  ChallengeMonth? _month;

  /// The day turning into a star, while [_pop] runs.
  int? _popping;

  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _arrive = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  static const _background = Color(0xFF2A2F36);
  static const _glowFrom = Color(0xFFF2C94C);
  static const _glowTo = Color(0xFFFF8A00);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _glow.dispose();
    _pop.dispose();
    _arrive.dispose();
    super.dispose();
  }

  Future<ChallengeMonth> _load() async {
    final month = await _services.challenges.thisMonth();
    if (mounted) setState(() => _month = month);
    return month;
  }

  Future<void> _play(ChallengeMonth month, int day) async {
    final challenge = ChallengeDay(
      year: month.year,
      month: month.month,
      day: day,
      catchUp: day != month.today,
    );
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PlayScreen(services: _services, challenge: challenge),
      ),
    );
    final after = await _load();
    if (!mounted) return;
    final solved = after.solved.difference(month.solved);
    if (solved.isEmpty || MediaQuery.disableAnimationsOf(context)) return;
    await _celebrate(solved.first);
  }

  /// [day] turns into a star, then the ring lands on the next day.
  Future<void> _celebrate(int day) async {
    setState(() => _popping = day);
    await _pop.forward(from: 0);
    if (!mounted) return;
    setState(() => _popping = null);
    unawaited(_arrive.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) {
    final month = _month;
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _topBar(context),
            if (month == null)
              const Expanded(child: Center(child: PixelLoadingWidget()))
            else
              ..._calendar(context, month),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          PixelIconButtonWidget(
            key: const ValueKey('challenge-back'),
            icon: PixelIcon.back,
            tooltip: l10n.hudHome,
            onPressed: () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.challengeTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TitleFont.of(context, size: 24, color: PixelPalette.paper),
            ),
          ),
          const SizedBox(width: 8),
          PixelIconButtonWidget(
            key: const ValueKey('challenge-cups'),
            icon: PixelIcon.trophyGold,
            tooltip: l10n.cupsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => CupsScreen(services: _services),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _calendar(BuildContext context, ChallengeMonth month) {
    final popping = _popping;
    final target = popping ?? month.target;
    return [
      Expanded(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          child: CustomPaint(
            painter: const PixelFramePainter(
              face: PixelPalette.paper,
              highlight: Colors.white,
              depth: 2,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 18),
              child: _sheet(context, month, target),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
        child: ChallengePlayButtonWidget(
          day: popping == null ? target : null,
          coins: _services.economy.challengeCoins,
          onPlay: () => _play(month, target!),
        ),
      ),
    ];
  }

  Widget _sheet(BuildContext context, ChallengeMonth month, int? target) {
    final locale = Localizations.localeOf(context).toString();
    final title = toBeginningOfSentenceCase(
      DateFormat.yMMMM(locale).format(DateTime(month.year, month.month)),
    );
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: PixelPalette.paperInk,
          ),
        ),
        const SizedBox(height: 6),
        ChallengeCupBarWidget(stars: _starsShown(month), days: month.days),
        const SizedBox(height: 12),
        Expanded(
          child: AnimatedBuilder(
            animation: Listenable.merge([_glow, _pop, _arrive]),
            builder: (context, _) => ChallengeGridWidget(
              month: month,
              target: target,
              glow: Color.lerp(_glowFrom, _glowTo, _glow.value)!,
              popping: _popping,
              pop: _pop.value,
              ringScale: ChallengePop.arriveAt(_arrive.value),
            ),
          ),
        ),
        const ChallengeLegendWidget(),
      ],
    );
  }

  /// The day turning into a star counts once it is one.
  int _starsShown(ChallengeMonth month) =>
      _popping == null ? month.stars : month.stars - 1;
}
