
import 'package:material_ui/material_ui.dart' hide Ink;

import '../art/scenes.dart';
import '../core/app.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../ui/bits.dart';
import '../ui/kit.dart';
import 'play.dart';
import 'shop.dart';

/// Lance une partie, avec ou sans le flash info.
void launchGame(BuildContext context, Session s, {bool briefing = true}) {
  final nav = Navigator.of(context);
  if (s.over || !briefing || s.game.found.isNotEmpty) {
    nav.pushAndRemoveUntil(irisRoute<void>(PlayScreen(s), name: 'play'), (r) => r.isFirst);
  } else {
    nav.pushAndRemoveUntil(irisRoute<void>(FlashScreen(s)), (r) => r.isFirst);
  }
}

class CasesScreen extends StatelessWidget {
  const CasesScreen({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final wide = isWide(context);
      final cases = app.catalog!.cases;
      return GamePage(
        title: tr('Choisis ton affaire', 'Pick your case'),
        color: const Color(0xFFE8487F),
        maxWidth: 1360,
        actions: [RoundButton(Glyph.cart, label: tr('Boutique', 'Shop'), color: Pal.mustard, onTap: () => Navigator.of(context).push(irisRoute(const ShopScreen())))],
        child: LayoutBuilder(
          builder: (context, box) {
            final cols = wide ? 2 : (box.maxWidth > 680 ? 2 : 1);
            final w = (box.maxWidth - 32 - (cols - 1) * 18) / cols;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Wrap(
                spacing: 18,
                runSpacing: 18,
                children: [for (final (i, c) in cases.indexed) SizedBox(width: w, child: PopIn(delay: i * 80, child: CaseCard(c)))],
              ),
            );
          },
        ),
      );
    },
  );
}

class CaseCard extends StatelessWidget {
  const CaseCard(this.c, {super.key});
  final CaseInfo c;
  @override
  Widget build(BuildContext context) {
    final open = app.unlockedCase(c);
    final solved = app.me?.solved[c.id]?.length ?? 0;
    final rank = app.me?.bestRank[c.id];
    return Squish(
      onTap: () => _open(context),
      label: '${c.title}. ${c.hook} ${open ? '' : tr('Verrouillé', 'Locked')}',
      builder: (context, hover, press) => Transform.rotate(
        angle: hover ? -.006 : 0,
        child: InkBox(
          color: hover ? Pal.white : Pal.paper,
          radius: 26,
          stroke: 4.5,
          lift: 8 * (1 - press),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: AspectRatio(
                  aspectRatio: 1.9,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FittedBox(fit: BoxFit.cover, alignment: const Alignment(0, .3), clipBehavior: Clip.hardEdge, child: SizedBox(width: 800, height: 500, child: SceneView(c.id))),
                      if (!open) const ColoredBox(color: Color(0x8817132B)),
                      if (!open) const Center(child: InkIcon(Glyph.lock, size: 64, color: Pal.mustard)),
                      Positioned(
                        left: 10,
                        top: 10,
                        child: c.free ? Tag(tr('GRATUIT', 'FREE'), color: Pal.mint, fg: Pal.ink, size: 14) : (open ? Tag(tr('DÉBLOQUÉ', 'UNLOCKED'), color: Pal.mustard, fg: Pal.ink, size: 14) : const SizedBox.shrink()),
                      ),
                      if (rank != null)
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Tag(tr('Rang $rank', 'Rank $rank'), color: Pal.tomato, fg: Pal.ink, size: 15, icon: Glyph.trophy),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(c.title, style: T.shout(26)),
              const SizedBox(height: 4),
              Text(c.hook, style: T.body(16.5)),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < c.truths; i++) Padding(padding: const EdgeInsets.only(right: 4), child: InkIcon(Glyph.star, size: 24, color: i < solved ? Pal.mustard : const Color(0xFFD9CDB2))),
                  const SizedBox(width: 6),
                  Expanded(child: Text(tr('$solved vérité${solved > 1 ? 's' : ''} sur ${c.truths}', '$solved of ${c.truths} truths'), style: T.body(14.5, weight: 600))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) => showSheet<void>(context, maxWidth: 680, (context) => CaseSheet(c));
}

/// Fiche d'une affaire : suspects, modificateur, départ.
class CaseSheet extends StatefulWidget {
  const CaseSheet(this.c, {super.key});
  final CaseInfo c;
  @override
  State<CaseSheet> createState() => _CaseSheetState();
}

class _CaseSheetState extends State<CaseSheet> {
  bool _busy = false;
  String? _twist, _error;

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final s = await Session.start(caseId: widget.c.id, twist: _twist);
      if (mounted) launchGame(context, s);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorText(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final open = app.unlockedCase(c);
    final choose = app.me?.grants.contains('twists') ?? false;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(c.title, style: T.shout(30), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text('${c.place}, ${c.time}', style: T.type(15), textAlign: TextAlign.center),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 190,
            child: LineupWall(
              color: scenes[c.id]!.color,
              step: 46,
              numbers: false,
              child: Row(children: [for (final p in c.suspects) Expanded(child: Padding(padding: const EdgeInsets.only(top: 14), child: SuspectView(p.id, mood: Mood.nervous)))]),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final p in c.suspects)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text.rich(TextSpan(children: [TextSpan(text: '${p.name}. ', style: T.shout(16.5)), TextSpan(text: p.bio)]), style: T.body(15.5)),
          ),
        const SizedBox(height: 8),
        if (open) ...[
          if (choose) ...[
            Text(tr('Choisis ta dinguerie', 'Pick your twist'), style: T.shout(18)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in [null, ...app.catalog!.twists])
                  Squish(
                    selected: _twist == t?.id,
                    onTap: () => setState(() => _twist = t?.id),
                    builder: (context, hover, press) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: _twist == t?.id ? Pal.mustard : Pal.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(width: 2.5),
                      ),
                      child: Text(t?.name ?? tr('Au hasard', 'Surprise me'), style: T.body(15, weight: 700)),
                    ),
                  ),
              ],
            ),
            if (_twist != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(app.catalog!.twist(_twist!).text, style: T.body(15))),
            const SizedBox(height: 14),
          ],
          if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: T.body(16, color: const Color(0xFFB3200F), weight: 700), textAlign: TextAlign.center)),
          InkButton(tr('Ouvrir l’enquête', 'Open the case'), icon: Glyph.search, size: BtnSize.big, expand: true, busy: _busy, onTap: _start),
        ] else
          InkButton(
            tr('Débloquer à la boutique', 'Unlock in the shop'),
            icon: Glyph.lock,
            size: BtnSize.big,
            expand: true,
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(irisRoute(const ShopScreen()));
            },
          ),
      ],
    );
  }
}

/// Le flash info qui ouvre chaque affaire.
class FlashScreen extends StatefulWidget {
  const FlashScreen(this.s, {super.key});
  final Session s;
  @override
  State<FlashScreen> createState() => _FlashScreenState();
}

class _FlashScreenState extends State<FlashScreen> {
  int _i = 0;
  bool _kept = false;

  @override
  void initState() {
    super.initState();
    audio
      ..music('scene')
      ..play('gavel', .5);
  }

  @override
  void dispose() {
    if (!_kept) widget.s.dispose();
    super.dispose();
  }

  void _enter() {
    _kept = true;
    Navigator.of(context).pushReplacement(irisRoute<void>(PlayScreen(widget.s), name: 'play'));
  }

  void _next() {
    if (_i >= widget.s.info.flash.length) return _enter();
    audio.play('whoosh', .6);
    setState(() => _i++);
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.s.info;
    final wide = isWide(context);
    final last = _i >= c.flash.length;
    final twist = widget.s.game.twist;
    return Scaffold(
      backgroundColor: Pal.ink,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: last ? null : _next,
        child: Stack(
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 1, end: 1.12),
                duration: const Duration(seconds: 14),
                builder: (context, v, child) => Transform.scale(scale: v, child: child),
                child: FittedBox(fit: BoxFit.cover, alignment: const Alignment(-.1, 0), clipBehavior: Clip.hardEdge, child: SizedBox(width: 1600, height: 1000, child: SceneView(c.id))),
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x8817132B), Color(0x0017132B), Color(0xDD17132B)], stops: [0, .35, .8]),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.all(wide ? 34 : 14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        PopIn(
                          child: InkBox(
                            color: Pal.tomato,
                            radius: 12,
                            lift: 4,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const InkIcon(Glyph.tv, size: 22),
                                const SizedBox(width: 8),
                                Text(tr('FLASH INFO', 'BREAKING NEWS'), style: T.shout(wide ? 26 : 20)),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        InkButton(tr('Passer', 'Skip'), size: BtnSize.small, color: Pal.paper, onTap: _enter),
                      ],
                    ),
                    const Spacer(),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child: last
                          ? PopIn(
                              key: const ValueKey('go'),
                              child: Column(
                                children: [
                                  InkTitle(c.title, size: wide ? 78 : 46, live: true),
                                  const SizedBox(height: 10),
                                  if (twist.id != 'normal')
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: InkBox(
                                        color: Pal.gum,
                                        child: Column(
                                          children: [
                                            Text(tr('DINGUERIE : ${twist.name}', 'TWIST: ${twist.name}'), style: T.shout(21), textAlign: TextAlign.center),
                                            const SizedBox(height: 4),
                                            Text(twist.text, style: T.body(16), textAlign: TextAlign.center),
                                          ],
                                        ),
                                      ),
                                    ),
                                  InkButton(tr('Entrer sur la scène', 'Enter the scene'), icon: Glyph.search, size: BtnSize.big, onTap: _enter),
                                ],
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                InkBox(
                                  lift: 8,
                                  stroke: 5,
                                  padding: EdgeInsets.all(wide ? 26 : 18),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(minHeight: wide ? 110 : 120),
                                    child: Typed(c.flash[_i], key: ValueKey(_i), style: T.shout(wide ? 34 : 23, height: 1.18)),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    for (var i = 0; i < c.flash.length; i++) Container(margin: const EdgeInsets.only(right: 6), width: 26, height: 8, decoration: BoxDecoration(color: i <= _i ? Pal.mustard : Pal.white.withValues(alpha: .4), borderRadius: BorderRadius.circular(6))),
                                    const Spacer(),
                                    InkButton(tr('Suite', 'Next'), icon: Glyph.arrow, onTap: _next),
                                  ],
                                ),
                              ],
                            ),
                    ),
                    SizedBox(height: wide ? 24 : 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ColoredBox(
                        color: Pal.mustard,
                        child: Marquee('${c.place}  •  ${c.time}  •  ${c.victim} : ${c.victimState}  •  '),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
