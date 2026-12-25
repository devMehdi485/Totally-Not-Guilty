import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Ink;

import '../art/brand.dart';
import '../art/ink.dart' show Ink;
import '../art/suspects.dart';
import '../core/app.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/voice.dart';
import '../ui/bits.dart';
import '../ui/clock.dart';
import '../ui/kit.dart';

/// La salle d'interrogatoire.
class Grill extends StatefulWidget {
  const Grill(this.s, {super.key, required this.onAccuse, this.wide = false});
  final Session s;
  final VoidCallback onAccuse;
  final bool wide;
  @override
  State<Grill> createState() => GrillState();
}

class GrillState extends State<Grill> {
  Session get s => widget.s;
  final _text = TextEditingController();
  final _focus = FocusNode();
  bool _keyboard = false;
  double _crackUntil = 0;

  @override
  void initState() {
    super.initState();
    voice.addListener(_onVoice);
    unawaited(voice.prepareMic().then((ok) {
      if (mounted && !ok) setState(() => _keyboard = true);
    }));
  }

  @override
  void dispose() {
    voice.removeListener(_onVoice);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onVoice() {
    if (mounted) setState(() {});
  }

  bool get _locked => s.thinking || s.game.questionsLeft <= 0;

  Future<void> toggleMic() async {
    if (voice.listening) return voice.stopListening();
    if (_locked) return;
    app.buzz(1);
    final ok = await voice.listen(s.ask);
    if (!mounted || ok) return;
    setState(() => _keyboard = true);
    toast(context, tr('Pas de micro ici. Pas grave : écris ta question !', 'No microphone here. No worries: type your question!'));
    _focus.requestFocus();
  }

  void _send([String? text]) {
    final q = (text ?? _text.text).trim();
    if (q.isEmpty || _locked) return;
    _text.clear();
    unawaited(s.ask(q));
  }

  Future<void> mytho() async {
    final st = s.state;
    if (st == null || !st.opened || s.thinking) return;
    if (st.cracked) return toast(context, tr('Déjà craqué. Laisse-le respirer.', 'Already cracked. Let them breathe.'));
    if (s.game.found.isEmpty) return toast(context, tr('Il te faut une preuve ! Va fouiller la scène.', 'You need evidence! Go search the scene.'));
    if (s.game.questionsLeft <= 0) return;
    voice.hush();
    final picked = await showSheet<Finding>(context, maxWidth: 680, (context) => _MythoSheet(s));
    if (picked == null || !mounted) return;
    final overlay = OverlayEntry(builder: (_) => _SlamOverlay(picked, number: s.info.spots.indexWhere((x) => x.id == picked.id) + 1));
    Overlay.of(context, rootOverlay: true).insert(overlay);
    audio.play('slam');
    app.buzz(2);
    s.setThinking(true);
    try {
      final pause = Future<void>.delayed(const Duration(milliseconds: 1150));
      final ok = await s.challenge(picked.id);
      await pause;
      overlay.remove();
      if (!mounted) return;
      audio.play(ok ? 'scream' : 'nope');
      app.buzz(ok ? 2 : 1);
      if (ok) {
        setState(() => _crackUntil = Clock.now + 4.2);
        Timer(const Duration(milliseconds: 4300), () => mounted ? setState(() {}) : null);
      }
      _banner(ok);
      final r = await s.react();
      if (!mounted) return;
      if (r != null) s.perform(r, scream: ok);
    } catch (e) {
      if (overlay.mounted) overlay.remove();
      if (mounted) toast(context, errorText(e));
    } finally {
      s.setThinking(false);
    }
  }

  void _banner(bool ok) {
    final since = Clock.now;
    late final OverlayEntry e;
    e = OverlayEntry(
      builder: (context) => IgnorePointer(
        child: Stack(
          children: [
            if (ok) Positioned.fill(child: Burst(since: since)),
            Align(
              alignment: const Alignment(0, -.35),
              child: PopIn(
                child: ok
                    ? StampView(tr('MENSONGE\nCASSÉ !', 'LIE\nBUSTED!'), width: 300)
                    : InkBox(
                        color: Pal.ink,
                        border: Pal.paper,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(tr('RATÉ !', 'NOPE!'), style: T.shout(38, color: Pal.tomato)),
                            Text(tr('Mauvaise preuve : −2 questions', 'Wrong evidence: −2 questions'), style: T.body(16, color: Pal.paper, weight: 700)),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(e);
    Timer(const Duration(milliseconds: 2100), () {
      if (e.mounted) e.remove();
    });
  }

  Future<void> _report() async {
    final reason = await showSheet<String>(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Signaler cette réplique', 'Report this line'), style: T.shout(24)),
          const SizedBox(height: 8),
          Text(tr('Les suspects improvisent grâce à une IA. Si une phrase te choque, dis-le-nous.', 'Suspects improvise with AI. If a line upsets you, tell us.'), style: T.body(16)),
          const SizedBox(height: 14),
          for (final (id, label) in [
            ('offensive', tr('Insultant ou haineux', 'Offensive or hateful')),
            ('sexual', tr('Sexuel ou choquant', 'Sexual or shocking')),
            ('broken', tr('Incohérent avec l’enquête', 'Doesn’t fit the case')),
          ])
            Padding(padding: const EdgeInsets.only(bottom: 10), child: InkButton(label, color: Pal.white, expand: true, onTap: () => Navigator.pop(context, id))),
        ],
      ),
    );
    if (reason == null) return;
    try {
      await s.report(s.line, reason);
      if (mounted) toast(context, tr('Merci. Le suspect a reçu une note interne.', 'Thanks. The suspect got a stern memo.'), color: Pal.mint, fg: Pal.ink);
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final info = s.suspect;
      if (info == null) return const SizedBox.shrink();
      final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
      return Column(
        children: [
          if (!widget.wide && !typing)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
              child: Row(
                children: [
                  for (final (i, p) in s.info.suspects.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: SuspectTab(info: p, state: s.game.suspect(p.id), selected: p.id == s.current, onTap: () => unawaited(s.seat(p.id)))),
                  ],
                ],
              ),
            ),
          Expanded(child: _Stage(this, info)),
          _controls(context),
        ],
      );
    },
  );

  Widget _controls(BuildContext context) {
    final wide = widget.wide;
    final big = wide ? 86.0 : 74.0;
    if (s.game.questionsLeft <= 0 && !s.thinking) {
      return Container(
        color: Pal.paper,
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 18,
          runSpacing: 12,
          children: [
            Text(tr('Plus de questions. La justice t’attend.', 'Out of questions. Justice awaits.'), style: T.body(18, weight: 700)),
            InkButton(tr('Au procès !', 'To the trial!'), icon: Glyph.gavel, color: Pal.tomato, onTap: widget.onAccuse),
          ],
        ),
      );
    }
    final ideas = s.ideas.take(wide ? 6 : 5).toList();
    final cracked = s.state!.cracked;
    return Container(
      color: Pal.paper,
      padding: EdgeInsets.fromLTRB(wide ? 18 : 10, 10, wide ? 18 : 10, wide ? 16 : 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 38,
            child: voice.listening
                ? Center(
                    child: Text(voice.heard.isEmpty ? tr('Je t’écoute…', 'Listening…') : voice.heard, style: T.body(18, weight: 700), maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: ideas.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) => Squish(
                      onTap: _locked ? null : () => _send(ideas[i]),
                      builder: (context, hover, press) => Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: hover ? Pal.mustard : Pal.white,
                          border: Border.all(width: 2.5, color: Pal.ink.withValues(alpha: _locked ? .4 : 1)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(ideas[i], style: T.body(15, weight: 600, color: Pal.ink.withValues(alpha: _locked ? .55 : 1))),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 10),
          if (_keyboard) ...[
            InkField(
              controller: _text,
              focus: _focus,
              maxLength: 200,
              hint: tr('Ta question…', 'Your question…'),
              onSubmit: (_) {
                _send();
                _focus.requestFocus();
              },
              trailing: RoundButton(Glyph.send, label: tr('Envoyer', 'Send'), size: 42, color: Pal.mustard, onTap: _locked ? null : _send),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: RoundButton(
                    Glyph.keyboard,
                    label: tr('Écrire au clavier', 'Type instead'),
                    size: 52,
                    color: _keyboard ? Pal.mustard : Pal.white,
                    onTap: () {
                      setState(() => _keyboard = !_keyboard);
                      if (_keyboard) _focus.requestFocus();
                    },
                  ),
                ),
              ),
              _MicButton(size: big, listening: voice.listening, enabled: !_locked && voice.micReady != false, onTap: toggleMic),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: InkButton(
                    tr('MYTHO !', 'CAP!'),
                    color: Pal.tomato,
                    icon: wide ? Glyph.bolt : null,
                    onTap: s.thinking || cracked || !s.state!.opened ? null : mytho,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.size, required this.listening, required this.enabled, required this.onTap});
  final double size;
  final bool listening, enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: listening ? tr('Arrêter', 'Stop') : tr('Poser une question à la voix', 'Ask out loud'),
    child: Squish(
      onTap: enabled || listening ? onTap : null,
      sound: listening ? null : 'pop',
      label: listening ? tr('Arrêter l’écoute', 'Stop listening') : tr('Parler', 'Speak'),
      builder: (context, hover, press) => SizedBox.square(
        dimension: size + 18,
        child: CustomPaint(
          painter: _MicPainter(listening, enabled || listening, hover, press),
          child: Center(child: InkIcon(listening ? Glyph.stop : Glyph.mic, size: size * .48, color: listening ? Pal.white : Pal.ink)),
        ),
      ),
    ),
  );
}

class _MicPainter extends CustomPainter {
  _MicPainter(this.on, this.enabled, this.hover, this.press) : super(repaint: on ? Clock.fast : null);
  final bool on, enabled, hover;
  final double press;
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2 - 9;
    final k = Ink(canvas, t: on ? Clock.now : 0, w: 4.5, wob: 1.2);
    if (on) {
      // L'onde bouge comme une voix, même quand l'appareil ne donne pas le volume.
      final v = .5 + .5 * math.sin(Clock.now * 11) * math.sin(Clock.now * 4.3);
      canvas.drawCircle(c, r + 5 + v * 9, Paint()..color = Pal.tomato.withValues(alpha: .35));
    }
    k.fill(k.oval(c + Offset(0, 6 * (1 - press)), r), Pal.ink);
    k.fill(k.oval(c + Offset(0, 4 * press), r), !enabled ? const Color(0xFFD9CFBA) : on ? Pal.tomato : (hover ? const Color(0xFFFFD874) : Pal.mustard));
    k.line(k.oval(c + Offset(0, 4 * press), r));
  }

  @override
  bool shouldRepaint(_MicPainter o) => true;
}

/// La scène : mur, lampe qui se balance, suspect, table, bulle.
class _Stage extends StatelessWidget {
  const _Stage(this.g, this.info);
  final GrillState g;
  final SuspectInfo info;

  @override
  Widget build(BuildContext context) {
    final s = g.s;
    final st = s.state!;
    final color = suspectColors[info.id]!;
    final wide = g.widget.wide;
    final streamer = wide && app.streamer;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight, w = box.maxWidth;
        final small = h < 330;
        final textSize = (streamer ? 32.0 : wide ? 23.0 : (small ? 16.5 : 19.0)) * (app.bigText ? 1.25 : 1);
        final body = s.error != null
            ? Text(s.error!, style: T.body(textSize, color: const Color(0xFFB3200F), weight: 700), textAlign: TextAlign.center)
            : s.thinking || s.line.isEmpty
            ? SizedBox(width: 90, height: 34, child: const GooglyLoader())
            : Typed(s.line, style: T.body(textSize, weight: 600, height: 1.24), align: TextAlign.center);
        final bubble = ConstrainedBox(
          constraints: BoxConstraints(maxWidth: math.min(w - 24, streamer ? 980 : 760), maxHeight: h * (wide ? .42 : .5)),
          child: Bubble(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: SingleChildScrollView(child: AnimatedSize(duration: const Duration(milliseconds: 160), child: body))),
              ],
            ),
          ),
        );
        return ClipRect(
          child: Stack(
            children: [
              Positioned.fill(child: LineupWall(color: Color.lerp(color, Pal.ink, .1)!, step: math.max(56, h / 9), numbers: wide)),
              Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _LampPainter(color)))),
              Positioned(
                left: 0,
                right: 0,
                top: wide ? h * .27 : h * .3,
                bottom: small ? 4 : h * .035,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 380),
                  switchInCurve: Curves.easeOutBack,
                  transitionBuilder: (child, a) => SlideTransition(position: Tween(begin: const Offset(.6, 0), end: Offset.zero).animate(a), child: FadeTransition(opacity: a, child: child)),
                  child: SuspectView(
                    info.id,
                    key: ValueKey(info.id),
                    mood: s.thinking ? Mood.nervous : s.mood,
                    stress: s.thinking ? math.max(.4, st.stress) : st.stress * (st.cracked && Clock.now > g._crackUntil ? .55 : 1),
                    cracked: Clock.now < g._crackUntil,
                    look: s.thinking ? const Offset(.5, -.9) : null,
                    mouth: () => voice.mouth(info.id),
                  ),
                ),
              ),
              Positioned(left: 0, right: 0, bottom: 0, height: h * .13, child: CustomPaint(painter: _TablePainter())),
              Positioned(
                left: 0,
                right: 0,
                bottom: h * .02,
                child: Center(
                  child: InkBox(
                    color: Pal.mustard,
                    radius: 12,
                    lift: 3,
                    stroke: 3,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Text(info.name, style: T.shout(streamer ? 28 : wide ? 22 : 17)),
                  ),
                ),
              ),
              Positioned(left: 12, right: 12, top: wide ? 16 : 6, child: Center(child: bubble)),
              if (s.question.isNotEmpty && (streamer || (wide && h > 520)))
                Positioned(
                  left: 16,
                  bottom: h * .16,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: math.max(170, w * .24)),
                    child: InkBox(
                      color: Pal.ink,
                      border: Pal.paper,
                      lift: 0,
                      stroke: 2.5,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(tr('TOI', 'YOU'), style: T.type(13, color: Pal.mustard, bold: true)),
                          Text(s.question, style: T.body(streamer ? 21 : 16, color: Pal.paper, weight: 600)),
                        ],
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: wide ? 18 : 8,
                top: h * (wide ? .3 : .42),
                bottom: h * (wide ? .18 : .16),
                child: _StressMeter(st.stress, wide: wide),
              ),
              Positioned(
                left: wide ? 16 : 8,
                top: h * (wide ? .3 : .42),
                child: Column(
                  children: [
                    RoundButton(Glyph.volume, label: tr('Réécouter', 'Play again'), size: 40, sound: null, onTap: s.line.isEmpty ? null : s.repeat),
                    const SizedBox(height: 8),
                    RoundButton(Glyph.flag, label: tr('Signaler cette réplique', 'Report this line'), size: 40, onTap: s.line.isEmpty ? null : g._report),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LampPainter extends CustomPainter {
  _LampPainter(this.color) : super(repaint: Clock.fast);
  final Color color;
  @override
  void paint(Canvas canvas, Size s) {
    final a = app.calm ? 0.0 : math.sin(Clock.now * .9) * .09;
    canvas.save();
    canvas.translate(s.width / 2, -s.height * .12);
    canvas.rotate(a);
    final len = s.height * 1.15;
    final cone = Path()
      ..moveTo(-26, 0)
      ..lineTo(26, 0)
      ..lineTo(math.min(s.width * .42, len * .5), len)
      ..lineTo(-math.min(s.width * .42, len * .5), len)
      ..close();
    canvas.drawPath(
      cone,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0x88FFF3A6), const Color(0x22FFF3A6)]).createShader(Rect.fromLTWH(-s.width / 2, 0, s.width, len)),
    );
    canvas.restore();
    // Assombrit les bords : le suspect est seul au monde.
    canvas.drawRect(
      Offset.zero & s,
      Paint()..shader = RadialGradient(radius: .95, colors: [const Color(0x0017132B), const Color(0x7717132B)], stops: const [.55, 1]).createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(_LampPainter o) => o.color != color;
}

class _TablePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final k = Ink(canvas, w: 5, still: true);
    k.draw(k.poly([Offset(s.width * .04, s.height * .3), Offset(s.width * .96, s.height * .3), Offset(s.width * 1.04, s.height + 12), Offset(-s.width * .04, s.height + 12)]), const Color(0xFF7A4B2A), shade: .12);
    k.stroke([Offset(s.width * .1, s.height * .6), Offset(s.width * .4, s.height * .62)], color: const Color(0xFF5E3719), width: 3);
    k.stroke([Offset(s.width * .62, s.height * .78), Offset(s.width * .92, s.height * .76)], color: const Color(0xFF5E3719), width: 3);
  }

  @override
  bool shouldRepaint(_TablePainter o) => false;
}

/// Mythomètre : plus ça monte, plus ça sue.
class _StressMeter extends StatelessWidget {
  const _StressMeter(this.value, {required this.wide});
  final double value;
  final bool wide;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: tr('Mythomètre : panique du suspect', 'Cap-o-meter: how much they’re panicking'),
    child: Semantics(
      label: tr('Panique du suspect : ${(value * 100).round()} %', 'Suspect panic: ${(value * 100).round()}%'),
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value),
        duration: const Duration(milliseconds: 900),
        curve: Curves.elasticOut,
        builder: (context, v, _) => SizedBox(width: wide ? 46 : 34, child: CustomPaint(painter: _MeterPainter(v))),
      ),
    ),
  );
}

class _MeterPainter extends CustomPainter {
  _MeterPainter(this.v);
  final double v;
  @override
  void paint(Canvas canvas, Size s) {
    final k = Ink(canvas, w: 3.5, wob: .8, still: true);
    final r = s.width / 2;
    final bulb = Offset(r, s.height - r);
    final tube = Rect.fromLTRB(r * .5, 0, r * 1.5, s.height - r);
    final shape = Path.combine(PathOperation.union, k.box(tube, r * .5), k.oval(bulb, r - 2));
    k.fill(shape, Pal.white);
    final tint = Color.lerp(Pal.mint, Pal.tomato, v.clamp(0, 1))!;
    canvas.save();
    canvas.clipPath(shape);
    final top = tube.bottom - (tube.height - 8) * v.clamp(0, 1);
    canvas.drawRect(Rect.fromLTRB(0, top, s.width, s.height), Paint()..color = tint);
    canvas.restore();
    k.line(shape);
    for (var i = 1; i < 5; i++) {
      final y = tube.top + tube.height * i / 5;
      k.stroke([Offset(tube.left, y), Offset(tube.left + r * .4, y)], width: 2.4);
    }
    k.eyes(bulb, r * .8, r * .33, Pose(t: 1.31, mood: v > .6 ? Mood.panic : Mood.happy, look: const Offset(-.8, 0)));
  }

  @override
  bool shouldRepaint(_MeterPainter o) => o.v != v;
}

class _MythoSheet extends StatelessWidget {
  const _MythoSheet(this.s);
  final Session s;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(tr('Quelle preuve casse ce mensonge ?', 'Which evidence busts this lie?'), style: T.shout(25), textAlign: TextAlign.center),
      const SizedBox(height: 12),
      Bubble(
        tail: Alignment.topCenter,
        color: Color.lerp(suspectColors[s.current!], Pal.white, .6)!,
        child: Text('« ${s.state!.claim} »', style: T.type(17, bold: true), textAlign: TextAlign.center),
      ),
      const SizedBox(height: 6),
      Text(tr('Si tu te trompes, tu perds 2 questions.', 'Get it wrong and you lose 2 questions.'), style: T.body(15, weight: 600), textAlign: TextAlign.center),
      const SizedBox(height: 12),
      for (final f in s.game.found)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: EvidenceCard(f, number: s.info.spots.indexWhere((x) => x.id == f.id) + 1, compact: true, onTap: () => Navigator.pop(context, f)),
        ),
    ],
  );
}

/// « MYTHO ! » plein écran, preuve claquée sur la table.
class _SlamOverlay extends StatefulWidget {
  const _SlamOverlay(this.f, {required this.number});
  final Finding f;
  final int number;
  @override
  State<_SlamOverlay> createState() => _SlamOverlayState();
}

class _SlamOverlayState extends State<_SlamOverlay> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1150))..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Material(
      type: MaterialType.transparency,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 1.15;
          final size = MediaQuery.sizeOf(context);
          final shake = app.calm ? 0.0 : math.max(0.0, .5 - t) * 40;
          return Transform.translate(
            offset: Offset(math.sin(t * 90) * shake, math.cos(t * 77) * shake),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SpeedLines(t),
                    child: CustomPaint(
                      painter: _SlamText(tr('MYTHO !', 'CAP!'), t),
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(0, .5),
                  child: Transform.scale(
                    scale: t < .2 ? 0 : (t < .34 ? 2.2 - 1.2 * (t - .2) / .14 : 1),
                    child: Transform.rotate(
                      angle: -.06,
                      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: math.min(460, size.width - 48)), child: EvidenceCard(widget.f, number: widget.number)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

class _SpeedLines extends CustomPainter {
  _SpeedLines(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = Pal.tomato);
    final c = Offset(s.width / 2, s.height * .34);
    final far = s.longestSide * 1.2;
    final p = Path();
    for (var i = 0; i < 26; i++) {
      final a = i * math.pi / 13 + (t * 12).floor() * .07;
      p
        ..moveTo(c.dx + math.cos(a) * s.shortestSide * .3, c.dy + math.sin(a) * s.shortestSide * .3)
        ..lineTo(c.dx + math.cos(a) * far, c.dy + math.sin(a) * far)
        ..lineTo(c.dx + math.cos(a + .09) * far, c.dy + math.sin(a + .09) * far)
        ..close();
    }
    canvas.drawPath(p, Paint()..color = Pal.mustard);
    if (t < .12) canvas.drawRect(Offset.zero & s, Paint()..color = Pal.white.withValues(alpha: 1 - t / .12));
  }

  @override
  bool shouldRepaint(_SpeedLines o) => true;
}

class _SlamText extends CustomPainter {
  _SlamText(this.text, this.t);
  final String text;
  final double t;
  @override
  void paint(Canvas canvas, Size s) {
    final k = t < .16 ? 3.2 - 2.2 * t / .16 : 1 + math.sin(t * 30) * .02;
    canvas.save();
    canvas.translate(s.width / 2, s.height * .32);
    canvas.rotate(-.07);
    canvas.scale(k);
    paintInkText(canvas, text, Offset.zero, size: math.min(210, s.width * .23), t: Clock.now, maxWidth: s.width * .92);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SlamText o) => true;
}
