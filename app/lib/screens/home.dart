import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Ink;

import '../core/app.dart';
import '../core/audio.dart';
import '../core/session.dart';
import '../ui/kit.dart';
import 'cases.dart';
import 'settings.dart';
import 'shop.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    audio.music('menu');
  }

  Future<void> _daily() async {
    setState(() => _busy = true);
    try {
      final s = await Session.start(daily: true);
      if (mounted) launchGame(context, s);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  void _go(Widget page) => Navigator.of(context).push(irisRoute(page));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Pal.blue,
    body: ListenableBuilder(
      listenable: app,
      builder: (context, _) => LineupWall(child: SafeArea(bottom: false, child: isWide(context) ? _wide(context) : _tall(context))),
    ),
  );

  Widget _play(BtnSize size) => InkButton(tr('Mener l’enquête', 'Start sleuthing'), icon: Glyph.search, size: size, expand: true, sound: 'pop', onTap: () => _go(const CasesScreen()));

  Widget _wide(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logo = math.min(size.width * .36, size.height * .66);
    return Stack(
      children: [
        Positioned(left: size.width * .4, right: 0, top: size.height * .1, bottom: 0, child: const Lineup()),
        Padding(
          padding: EdgeInsets.fromLTRB(size.width * .045, 28, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.end, children: _corner()),
              const Spacer(),
              PopIn(child: LogoView(width: logo)),
              SizedBox(height: size.height * .02),
              SizedBox(
                width: logo * .92,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(tr('Ils ont tous quelque chose à cacher. Fais-les craquer à la voix.', 'They’re all hiding something. Crack them with your voice.'), style: T.body(21, color: Pal.white, weight: 600)),
                    SizedBox(height: size.height * .028),
                    PopIn(delay: 120, child: _play(BtnSize.big)),
                    const SizedBox(height: 14),
                    PopIn(delay: 220, child: DailyCard(busy: _busy, onTap: _daily)),
                  ],
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tall(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        Positioned(left: 0, right: 0, top: size.height * .3, bottom: size.height * .27, child: const Lineup(count: 3)),
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: _corner()),
            ),
            const SizedBox(height: 8),
            PopIn(child: LogoView(width: math.min(size.width * .86, size.height * .38))),
            const Spacer(),
            Container(
              decoration: const BoxDecoration(
                color: Pal.ink,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: EdgeInsets.fromLTRB(18, 18, 18, 18 + MediaQuery.paddingOf(context).bottom),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: [
                    PopIn(delay: 120, child: _play(BtnSize.big)),
                    const SizedBox(height: 12),
                    PopIn(delay: 220, child: DailyCard(busy: _busy, onTap: _daily)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _corner() => [
    LevelBadge(onTap: () => _go(const SettingsScreen(section: 'account'))),
    const SizedBox(width: 10),
    RoundButton(Glyph.cart, label: tr('Boutique', 'Shop'), color: Pal.mustard, onTap: () => _go(const ShopScreen())),
    const SizedBox(width: 10),
    RoundButton(Glyph.gear, label: tr('Réglages', 'Settings'), onTap: () => _go(const SettingsScreen())),
  ];
}

/// Le tapissage : les suspects se relaient contre le mur.
class Lineup extends StatefulWidget {
  const Lineup({super.key, this.count = 4});
  final int count;
  @override
  State<Lineup> createState() => _LineupState();
}

class _LineupState extends State<Lineup> {
  static const _order = ['plumeone', 'mamie', 'fredo', 'rosa', 'kipik', 'zblorg', 'turbo', 'bajoues', 'yetina', 'carl', 'solange', 'fork'];
  static const _moods = [Mood.smug, Mood.nervous, Mood.angry, Mood.happy, Mood.calm];
  int _start = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => setState(() => _start++));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < widget.count; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                // Un seul suspect change à la fois.
                final turn = (_start + widget.count - 1 - i) ~/ widget.count;
                final id = _order[(i + turn * widget.count) % _order.length];
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 520),
                  switchInCurve: Curves.easeOutBack,
                  switchOutCurve: Curves.easeInBack,
                  transitionBuilder: (child, a) => SlideTransition(position: Tween(begin: const Offset(0, 1.1), end: Offset.zero).animate(a), child: child),
                  child: OverflowBox(
                    key: ValueKey(id),
                    maxWidth: double.infinity,
                    alignment: Alignment.bottomCenter,
                    child: LayoutBuilder(
                      builder: (context, box) => FractionallySizedBox(
                        child: SizedBox(
                          width: math.min(560, box.maxHeight / 1.2).clamp(0, 3000).toDouble(),
                          child: SuspectView(id, mood: _moods[(i + turn) % _moods.length], stress: _moods[(i + turn) % _moods.length] == Mood.nervous ? .55 : 0),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    ),
  );
}

class DailyCard extends StatelessWidget {
  const DailyCard({super.key, required this.busy, required this.onTap});
  final bool busy;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = app.catalog!;
    final info = c.caseOf(c.dailyCase);
    final done = app.dailyDone;
    final streak = app.me?.streak ?? 0;
    return Squish(
      onTap: busy ? null : onTap,
      label: tr('Crime du jour : ${info.title}', 'Daily crime: ${info.title}'),
      builder: (context, hover, press) => InkBox(
        color: hover ? Pal.white : Pal.paper,
        lift: 6 * (1 - press),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 88,
                height: 66,
                child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 320, height: 200, child: SceneView(info.id, live: false))),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Crime du jour', 'Daily crime'), style: T.shout(19)),
                  Text(
                    done ? tr('Résolu ! Le prochain arrive demain.', 'Done! Next one tomorrow.') : tr('${info.title}, la même enquête pour tout le monde', '${info.title}, same case for everyone'),
                    style: T.body(14, height: 1.2),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (busy) const SizedBox(width: 48, height: 26, child: GooglyLoader()) else if (streak > 0) Tag('$streak', icon: Glyph.flame, color: Pal.tomato, fg: Pal.ink, size: 16) else InkIcon(done ? Glyph.check : Glyph.arrow, size: 26),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }
}

/// Niveau du détective.
class LevelBadge extends StatelessWidget {
  const LevelBadge({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final me = app.me!;
    return Squish(
      onTap: onTap,
      label: tr('Niveau ${me.level}, ${me.wins} affaires résolues', 'Level ${me.level}, ${me.wins} cases solved'),
      builder: (context, hover, press) => InkBox(
        color: hover ? Pal.white : Pal.paper,
        radius: 16,
        stroke: 3,
        lift: 4 * (1 - press),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Niveau ${me.level}', 'Level ${me.level}'), style: T.shout(15)),
            const SizedBox(height: 4),
            Container(
              width: 84,
              height: 9,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Pal.white,
                border: Border.all(width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: me.levelProgress.clamp(0, 1), child: const ColoredBox(color: Pal.mint)),
            ),
          ],
        ),
      ),
    );
  }
}
