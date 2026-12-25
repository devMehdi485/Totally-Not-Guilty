import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Ink;

import '../art/suspects.dart';
import '../art/trial.dart';
import '../core/api.dart';
import '../core/app.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/voice.dart';
import '../ui/bits.dart';
import '../ui/clock.dart';
import '../ui/kit.dart';
import 'results.dart';
import 'streamer.dart';

/// Nom court du site, affiché sur les images partagées.
String get siteName => Uri.parse(apiBase).host.replaceFirst('www.', '');

TrialShow showOf(Session s, {String quote = '', String? accused}) {
  final v = s.game.verdict;
  return TrialShow(
    suspects: [for (final p in s.info.suspects) p.id],
    names: {for (final p in s.info.suspects) p.id: p.name},
    caseTitle: s.info.title,
    french: s.game.lang == 'fr',
    accused: v?.accused ?? accused,
    correct: v?.correct ?? false,
    culprit: v?.culprit,
    quote: quote,
    escape: v?.escape ?? '',
    rank: v?.rank ?? '',
    site: const {'localhost', '127.0.0.1', '10.0.2.2'}.contains(siteName) ? '' : siteName,
  );
}

void openResults(BuildContext context, Session s) {
  final last = s.game.suspect(s.game.verdict!.accused).log.lastWhere((l) => !l.mine, orElse: () => LogLine({'who': 'suspect', 'text': '', 'emotion': 'calm'}));
  Navigator.of(context).pushAndRemoveUntil(irisRoute<void>(ResultsScreen(s, quote: last.text)), (r) => r.isFirst);
}

/// Le procès : qui, pourquoi, avec quelle preuve, puis le grand moment.
class TrialScreen extends StatefulWidget {
  const TrialScreen(this.s, {super.key, required this.stream});
  final Session s;
  final StreamDesk stream;
  @override
  State<TrialScreen> createState() => _TrialScreenState();
}

class _TrialScreenState extends State<TrialScreen> {
  Session get s => widget.s;
  int _step = 0;
  String? _who, _why;

  void _next(void Function() pick) => setState(() {
    pick();
    _step++;
  });

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final titles = [
      tr('Qui a fait le coup ?', 'Who did it?'),
      tr('Pourquoi ?', 'Why?'),
      tr('Avec quelle preuve ?', 'What’s your proof?'),
    ];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (done, _) {
        if (!done) setState(() => _step--);
      },
      child: GamePage(
        title: titles[_step],
        color: const Color(0xFF5B2BD9),
        maxWidth: 1360,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.12, 0), end: Offset.zero).animate(a), child: child)),
          child: KeyedSubtree(
            key: ValueKey(_step),
            child: switch (_step) {
              0 => _pickWho(wide),
              1 => _pickWhy(wide),
              _ => _pickProof(wide),
            },
          ),
        ),
      ),
    );
  }

  Widget _pickWho(bool wide) => ListenableBuilder(
    listenable: widget.stream,
    builder: (context, _) {
      final votes = widget.stream.code != null;
      final cards = [
        for (final (i, p) in s.info.suspects.indexed)
          PopIn(
            delay: i * 90,
            child: _WantedCard(p, s.game.suspect(p.id), wide: wide, votes: votes ? widget.stream.votes[i] : null, favourite: widget.stream.favourite == p.id, onTap: () => _next(() => _who = p.id)),
          ),
      ];
      return Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Expanded(
              child: wide
                  ? LayoutBuilder(
                      builder: (context, box) => Center(
                        child: SizedBox(
                          height: math.min(box.maxHeight, box.maxWidth / 3 * 1.62),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final c in cards) Expanded(child: Padding(padding: const EdgeInsets.all(10), child: c))]),
                        ),
                      ),
                    )
                  : Column(children: [for (final c in cards) Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: c))]),
            ),
            if (app.streamer)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: InkButton(
                    widget.stream.open ? tr('Fermer le vote (${widget.stream.total})', 'Close the vote (${widget.stream.total})') : tr('Demander au public', 'Ask the audience'),
                    icon: Glyph.people,
                    color: widget.stream.open ? Pal.tomato : Pal.mint,
                    busy: widget.stream.starting,
                    onTap: widget.stream.open ? widget.stream.stop : widget.stream.start,
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _pickWhy(bool wide) {
    final p = s.info.suspect(_who!);
    final choices = [
      for (final (i, m) in p.motives.indexed)
        PopIn(
          delay: i * 90,
          child: Padding(
            padding: EdgeInsets.only(bottom: wide ? 22 : 12),
            child: InkButton(m.name, color: [Pal.mustard, Pal.gum, Pal.mint][i], size: wide ? BtnSize.big : BtnSize.normal, expand: true, onTap: () => _next(() => _why = m.id)),
          ),
        ),
    ];
    if (wide) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(30, 0, 40, 0),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Padding(padding: const EdgeInsets.only(top: 20), child: SuspectView(p.id, mood: Mood.nervous, stress: .7)),
            ),
            const SizedBox(width: 30),
            Expanded(
              flex: 6,
              child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: choices)),
            ),
          ],
        ),
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              SizedBox(height: 230, child: SuspectView(p.id, mood: Mood.nervous, stress: .5)),
              const SizedBox(height: 14),
              ...choices,
            ],
          ),
        ),
      ),
    );
  }

  Widget _pickProof(bool wide) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: wide ? 1180 : 680),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, box) => Wrap(
                spacing: 20,
                runSpacing: wide ? 20 : 12,
                children: [
                  for (final (i, f) in s.game.found.indexed)
                    SizedBox(
                      width: wide ? (box.maxWidth - 20) / 2 : box.maxWidth,
                      child: PopIn(
                        delay: i * 60,
                        child: EvidenceCard(f, number: s.info.spots.indexWhere((x) => x.id == f.id) + 1, compact: !wide, onTap: () => _go(f.id)),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: wide ? 24 : 14),
            InkButton(tr('Aucune preuve, mais une INTUITION', 'No proof, just a GUT FEELING'), color: Pal.paper, onTap: () => _go(null)),
          ],
        ),
      ),
    ),
  );

  void _go(String? proof) {
    unawaited(widget.stream.stop());
    unawaited(Navigator.of(context).pushAndRemoveUntil(irisRoute<void>(VerdictScreen(s, who: _who!, why: _why!, proof: proof)), (r) => r.isFirst || r.settings.name == 'play'));
  }
}

class _WantedCard extends StatelessWidget {
  const _WantedCard(this.p, this.st, {required this.wide, required this.onTap, this.votes, this.favourite = false});
  final SuspectInfo p;
  final SuspectState st;
  final bool wide, favourite;
  final int? votes;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: LineupWall(
        color: suspectColors[p.id]!,
        step: 44,
        numbers: false,
        child: Padding(padding: const EdgeInsets.only(top: 8), child: SuspectView(p.id, mood: st.cleared ? Mood.happy : Mood.nervous, stress: st.cleared ? 0 : .3)),
      ),
    );
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: wide ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(p.name, style: T.shout(wide ? 27 : 21), textAlign: wide ? TextAlign.center : TextAlign.start),
        const SizedBox(height: 3),
        Text(p.role, style: T.body(wide ? 16 : 14, height: 1.15), textAlign: wide ? TextAlign.center : TextAlign.start, maxLines: 2, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 7),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (st.cleared) Tag(tr('HORS DE CAUSE', 'CLEARED'), color: Pal.mint, fg: Pal.ink, size: 12) else if (st.cracked) Tag(tr('A CRAQUÉ', 'CRACKED'), color: Pal.tomato, fg: Pal.ink, size: 12),
            if (votes != null) Tag(tr('$votes votes', '$votes votes'), color: favourite ? Pal.mustard : Pal.ink, fg: favourite ? Pal.ink : Pal.paper, icon: Glyph.people, size: 12),
          ],
        ),
      ],
    );
    return Squish(
      onTap: onTap,
      label: tr('Accuser ${p.name}', 'Accuse ${p.name}'),
      builder: (context, hover, press) => Transform.rotate(
        angle: hover ? -.012 : 0,
        child: InkBox(
          color: hover ? Pal.white : Pal.paper,
          radius: 24,
          stroke: 4.5,
          lift: 7 * (1 - press),
          padding: const EdgeInsets.all(12),
          child: wide
              ? Column(children: [Expanded(child: picture), const SizedBox(height: 12), text, const SizedBox(height: 4)])
              : Row(children: [AspectRatio(aspectRatio: .92, child: picture), const SizedBox(width: 14), Expanded(child: text)]),
        ),
      ),
    );
  }
}

/// Le grand moment. Pensé pour être filmé : tout tient sur un seul dessin plein écran.
class VerdictScreen extends StatefulWidget {
  const VerdictScreen(this.s, {super.key, required this.who, required this.why, required this.proof});
  final Session s;
  final String who, why;
  final String? proof;
  @override
  State<VerdictScreen> createState() => _VerdictScreenState();
}

class _VerdictScreenState extends State<VerdictScreen> {
  Session get s => widget.s;
  Act _act = Act.sweep;
  double _since = Clock.now;
  String _quote = '';
  String? _error;
  bool _busy = false, _done = false, _canShout = false;
  Timer? _roll;

  @override
  void initState() {
    super.initState();
    audio
      ..music('trial')
      ..play('gavel');
    _roll = Timer(const Duration(milliseconds: 900), _listen);
  }

  @override
  void dispose() {
    _roll?.cancel();
    super.dispose();
  }

  Future<void> _listen() async {
    if (!mounted) return;
    audio.play('drumroll', .8);
    _roll = Timer.periodic(const Duration(milliseconds: 3200), (_) => audio.play('drumroll', .8));
    setState(() => _canShout = true);
    await _hear();
  }

  /// N'importe quel cri suffit : devant un public, personne n'articule.
  Future<void> _hear() async {
    if (!mounted || _busy || voice.micReady == false) return;
    await voice.listen((_) => _slam());
  }

  Future<void> _slam() async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    unawaited(voice.cancelListening());
    try {
      final v = await s.accuse(widget.who, widget.why, widget.proof);
      final line = s.react();
      if (!mounted) return;
      _roll?.cancel();
      audio
        ..music(null)
        ..play('slam')
        ..play('gasp', .7);
      app.buzz(2);
      setState(() {
        _act = Act.slam;
        _since = Clock.now;
      });
      if (v.correct) {
        Timer(const Duration(milliseconds: 420), () => audio.play('scream'));
        Timer(const Duration(milliseconds: 1500), () => audio.play('win'));
      } else {
        Timer(const Duration(milliseconds: 1500), () {
          audio
            ..play('stamp')
            ..play('lose', .8);
          app.buzz(2);
        });
      }
      await Future<void>.delayed(const Duration(milliseconds: 2300));
      final r = await line;
      if (!mounted) return;
      setState(() => _quote = r?.text ?? s.info.suspect(widget.who).scream);
      await voice.say(s.info.suspect(widget.who), _quote, scream: v.correct);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (mounted) setState(() => _done = true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = errorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      backgroundColor: Pal.ink,
      body: Stack(
        children: [
          // Sur téléphone, le bas de l'écran reste libre pour le bouton : rien ne cache la fuite du coupable.
          Positioned.fill(
            bottom: _act == Act.slam && !isWide(context) ? 92 + MediaQuery.paddingOf(context).bottom : 0,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _TrialPainter(
                  show: showOf(s, quote: _quote, accused: widget.who),
                  act: _act,
                  since: _since,
                  prompt: _canShout,
                  mouth: () => voice.mouth(widget.who),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: isWide(context) && _act == Act.slam ? Alignment.bottomRight : Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: _act == Act.sweep
                    ? AnimatedOpacity(
                        opacity: _canShout ? 1 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: Flex(
                          direction: isWide(context) ? Axis.horizontal : Axis.vertical,
                          spacing: 14,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_error != null) Tag(_error!, size: 16),
                            ListenableBuilder(
                              listenable: voice,
                              builder: (context, _) => voice.listening
                                  ? Tag(tr('Le micro écoute : crie !', 'The mic is on: shout!'), icon: Glyph.mic, size: 16)
                                  : const SizedBox.shrink(),
                            ),
                            InkButton(tr('COUPABLE !', 'GUILTY!'), icon: Glyph.gavel, size: BtnSize.big, color: Pal.tomato, sound: null, busy: _busy, onTap: _canShout ? _slam : null),
                          ],
                        ),
                      )
                    : AnimatedOpacity(
                        opacity: _done ? 1 : 0,
                        duration: const Duration(milliseconds: 300),
                        child: IgnorePointer(ignoring: !_done, child: InkButton(tr('Voir le verdict', 'See the verdict'), icon: Glyph.arrow, onTap: () => openResults(context, s))),
                      ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _TrialPainter extends CustomPainter {
  _TrialPainter({required this.show, required this.act, required this.since, required this.prompt, required this.mouth}) : super(repaint: Clock.fast);
  final TrialShow show;
  final Act act;
  final double since;
  final bool prompt;
  final double Function() mouth;
  @override
  void paint(Canvas canvas, Size size) => paintTrial(canvas, size, show, act, Clock.now - since, clock: Clock.now, talk: mouth(), prompt: prompt, calm: app.calm);
  @override
  bool shouldRepaint(_TrialPainter o) => true;
}
