import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Ink;

import '../art/ink.dart' show Ink, noise;
import '../art/suspects.dart';
import '../core/app.dart';
import '../core/models.dart';
import '../core/session.dart';
import 'clock.dart';
import 'kit.dart';

/// Texte qui se tape tout seul. La place finale est réservée dès le début : rien ne saute.
class Typed extends StatefulWidget {
  const Typed(this.text, {super.key, required this.style, this.align = TextAlign.start, this.speed = 46});
  final String text;
  final TextStyle style;
  final TextAlign align;

  /// Caractères par seconde.
  final double speed;
  @override
  State<Typed> createState() => _TypedState();
}

class _TypedState extends State<Typed> {
  Timer? _timer;
  int _n = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(Typed old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _start();
  }

  void _start() {
    _timer?.cancel();
    _n = app.calm ? widget.text.length : 0;
    if (app.calm) return;
    _timer = Timer.periodic(const Duration(milliseconds: 40), (t) {
      if (!mounted) return t.cancel();
      setState(() => _n = math.min(widget.text.length, _n + math.max(1, (widget.speed * .04).round())));
      if (_n >= widget.text.length) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.text,
    liveRegion: true,
    excludeSemantics: true,
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(text: widget.text.substring(0, _n)),
          TextSpan(text: widget.text.substring(_n), style: const TextStyle(color: Color(0x00000000))),
        ],
      ),
      style: widget.style,
      textAlign: widget.align,
    ),
  );
}

/// Bulle de dialogue avec sa pointe.
class Bubble extends StatelessWidget {
  const Bubble({super.key, required this.child, this.tail = Alignment.bottomCenter, this.color = Pal.white});
  final Widget child;
  final Alignment tail;
  final Color color;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BubblePainter(tail, color),
    child: Padding(padding: EdgeInsets.fromLTRB(20, tail.y < 0 ? 28 : 16, 20, tail.y > 0 ? 34 : 16), child: child),
  );
}

class _BubblePainter extends CustomPainter {
  _BubblePainter(this.tail, this.color);
  final Alignment tail;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final k = Ink(canvas, w: 4, wob: 1.2, still: true);
    final up = tail.y < 0, down = tail.y > 0;
    final r = Rect.fromLTRB(2, up ? 14 : 2, size.width - 2, size.height - (down ? 20 : 2));
    final x = r.center.dx + tail.x * r.width * .38;
    final body = Path.combine(
      PathOperation.union,
      k.box(r, 22),
      down
          ? k.poly([Offset(x - 16, r.bottom - 6), Offset(x + 6, r.bottom + 18), Offset(x + 20, r.bottom - 6)])
          : up
          ? k.poly([Offset(x - 16, r.top + 6), Offset(x + 6, r.top - 13), Offset(x + 20, r.top + 6)])
          : Path(),
    );
    k.fill(body, color);
    k.line(body);
  }

  @override
  bool shouldRepaint(_BubblePainter o) => o.color != color || o.tail != tail;
}

/// Jauge de questions : chaque ampoule est une question restante.
class QuestionPips extends StatelessWidget {
  const QuestionPips({super.key, required this.left, required this.max, this.size = 13, this.color = Pal.mustard});
  final int left, max;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: tr('$left questions restantes', '$left questions left'),
    child: Semantics(
      label: tr('$left questions restantes sur $max', '$left of $max questions left'),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < max; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              margin: EdgeInsets.only(right: size * .28),
              width: size * .62,
              height: i < left ? size : size * .55,
              decoration: BoxDecoration(
                color: i >= left ? Pal.ink.withValues(alpha: .35) : (left <= 3 ? Pal.tomato : color),
                borderRadius: BorderRadius.circular(size),
                border: Border.all(width: 1.6),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Pièce à conviction, sur sa fiche cartonnée.
class EvidenceCard extends StatelessWidget {
  const EvidenceCard(this.f, {super.key, required this.number, this.compact = false, this.onTap, this.selected = false});
  final Finding f;
  final int number;
  final bool compact, selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final body = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EvidenceTent(number, size: compact ? 34 : 46),
        SizedBox(width: compact ? 10 : 14),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(f.title, style: T.shout(compact ? 17 : 22)),
              SizedBox(height: compact ? 3 : 8),
              Text(f.text, style: T.type(compact ? 14.5 : 17, height: 1.3)),
            ],
          ),
        ),
      ],
    );
    final pad = EdgeInsets.all(compact ? 12 : 18);
    if (onTap == null) return InkBox(color: selected ? Pal.mustard : Pal.cream, radius: 14, lift: compact ? 3 : 5, stroke: 3, padding: pad, seed: number, child: body);
    return Squish(
      onTap: onTap,
      label: '${f.title}. ${f.text}',
      selected: selected,
      builder: (context, hover, press) => InkBox(color: selected ? Pal.mustard : (hover ? Pal.white : Pal.cream), radius: 14, lift: 4 * (1 - press), stroke: 3, padding: pad, seed: number, child: body),
    );
  }
}

/// Chevalet jaune numéroté.
class EvidenceTent extends StatelessWidget {
  const EvidenceTent(this.number, {super.key, this.size = 40, this.done = false});
  final int number;
  final double size;
  final bool done;
  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(size, size * .92), painter: _TentPainter(number, done));
}

class _TentPainter extends CustomPainter {
  _TentPainter(this.n, this.done);
  final int n;
  final bool done;
  @override
  void paint(Canvas canvas, Size s) {
    final u = s.width / 40;
    final k = Ink(canvas, w: 3 * u, wob: .5 * u, still: true);
    k.fill(k.poly([Offset(9 * u, 3 * u), Offset(31 * u, 3 * u), Offset(38 * u, 34 * u), Offset(2 * u, 34 * u)]).shift(Offset(0, 3 * u)), Pal.ink);
    final p = k.poly([Offset(9 * u, 3 * u), Offset(31 * u, 3 * u), Offset(38 * u, 34 * u), Offset(2 * u, 34 * u)]);
    k.fill(p, done ? Pal.mint : Pal.mustard);
    k.line(p);
    final tp = TextPainter(text: TextSpan(text: '$n', style: T.shout(23 * u, height: 1)), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(s.width / 2 - tp.width / 2, 19 * u - tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_TentPainter o) => o.n != n || o.done != done;
}

/// Vignette d'un suspect : dossier à gauche sur PC, onglet sur téléphone.
class SuspectTab extends StatelessWidget {
  const SuspectTab({super.key, required this.info, required this.state, required this.selected, required this.onTap, this.wide = false});
  final SuspectInfo info;
  final SuspectState state;
  final bool selected, wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = suspectColors[info.id]!;
    final (String label, Color tint) = state.cleared
        ? (tr('HORS DE CAUSE', 'CLEARED'), Pal.mint)
        : state.cracked
        ? (tr('A CRAQUÉ', 'CRACKED'), Pal.tomato)
        : state.opened
        ? (tr('INTERROGÉ', 'QUESTIONED'), Pal.mustard)
        : (tr('À VOIR', 'NEW'), Pal.paper);
    final face = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: color,
        child: SizedBox(
          width: wide ? 78 : double.infinity,
          height: wide ? 78 : 62,
          child: OverflowBox(
            maxWidth: wide ? 116 : 110,
            maxHeight: wide ? 140 : 132,
            alignment: const Alignment(0, -.72),
            child: SuspectView(info.id, live: false, mood: state.cleared ? Mood.happy : Mood.calm, stress: state.cleared ? 0 : state.stress * .6),
          ),
        ),
      ),
    );
    return Squish(
      onTap: onTap,
      selected: selected,
      label: '${info.name}, $label',
      builder: (context, hover, press) => InkBox(
        color: selected ? Pal.mustard : (hover ? Pal.white : Pal.paper),
        radius: 18,
        stroke: selected ? 4 : 3,
        lift: 4 * (1 - press),
        padding: EdgeInsets.all(wide ? 10 : 6),
        child: wide
            ? Row(
                children: [
                  face,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(info.name, style: T.shout(18), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text(info.role, style: T.body(13, height: 1.15), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Tag(label, color: Pal.ink, fg: tint, size: 11),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  face,
                  const SizedBox(height: 4),
                  FittedBox(fit: BoxFit.scaleDown, child: Text(info.name, style: T.shout(12.5), maxLines: 1)),
                  const SizedBox(height: 3),
                  Tag(label, color: Pal.ink, fg: tint, size: 9),
                ],
              ),
      ),
    );
  }
}

/// Carnet : ce qu'on a trouvé, ce qu'ils ont dit, ce qui a cassé.
class Notebook extends StatelessWidget {
  const Notebook(this.s, {super.key, this.scroll = true});
  final Session s;
  final bool scroll;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final g = s.game;
      final content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Head(Glyph.search, tr('Pièces à conviction', 'Evidence'), '${g.found.length}/${s.info.spots.length}'),
          if (g.found.isEmpty)
            Text(tr('Rien pour l’instant. Va fouiller la scène de crime, tout y a des yeux.', 'Nothing yet. Go search the crime scene, everything there has eyes.'), style: T.body(15, color: Pal.ink.withValues(alpha: .75))),
          for (final f in g.found) Padding(padding: const EdgeInsets.only(bottom: 10), child: EvidenceCard(f, number: s.info.spots.indexWhere((x) => x.id == f.id) + 1, compact: true)),
          const SizedBox(height: 12),
          _Head(Glyph.people, tr('Versions officielles', 'Official stories'), ''),
          for (final p in s.info.suspects) _SuspectNotes(p, g.suspect(p.id)),
        ],
      );
      return scroll ? SingleChildScrollView(padding: const EdgeInsets.all(16), child: content) : content;
    },
  );
}

class _Head extends StatelessWidget {
  const _Head(this.icon, this.text, this.count);
  final Glyph icon;
  final String text, count;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        InkIcon(icon, size: 21),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: T.shout(19))),
        if (count.isNotEmpty) Tag(count),
      ],
    ),
  );
}

class _SuspectNotes extends StatelessWidget {
  const _SuspectNotes(this.info, this.st);
  final SuspectInfo info;
  final SuspectState st;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: Color.lerp(suspectColors[info.id], Pal.paper, .72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(width: 2.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(info.name, style: T.shout(17))),
              if (st.cleared) Tag(tr('hors de cause', 'cleared'), color: Pal.mint, fg: Pal.ink, icon: Glyph.check, size: 12),
            ],
          ),
          const SizedBox(height: 5),
          if (!st.opened)
            Text(tr('Pas encore interrogé.', 'Not questioned yet.'), style: T.body(14.5, color: Pal.ink.withValues(alpha: .75)))
          else ...[
            Text(
              '« ${st.claim} »',
              style: T.type(14.5).copyWith(decoration: st.cracked ? TextDecoration.lineThrough : null, decorationThickness: 2.4, decorationColor: Pal.tomato),
            ),
            if (st.crack != null) ...[
              const SizedBox(height: 7),
              Tag(tr('MENSONGE CASSÉ', 'LIE BUSTED'), color: Pal.tomato, fg: Pal.ink, icon: Glyph.bolt, size: 11.5),
              const SizedBox(height: 4),
              Text(st.crack!, style: T.type(14.5, bold: true)),
            ],
            if (st.saw != null) ...[
              const SizedBox(height: 7),
              Tag(tr('A VU', 'SAW'), color: Pal.blue, fg: Pal.white, size: 11.5),
              const SizedBox(height: 4),
              Text(st.saw!, style: T.type(14.5)),
            ],
          ],
        ],
      ),
    ),
  );
}

/// Pluie de confettis et d'étoiles pour les bons moments.
class Burst extends StatelessWidget {
  const Burst({super.key, required this.since});

  /// Instant de départ, sur l'horloge du jeu.
  final double since;
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(painter: _BurstPainter(since), size: Size.infinite),
  );
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.since) : super(repaint: Clock.fast);
  final double since;
  @override
  void paint(Canvas canvas, Size s) {
    final t = Clock.now - since;
    if (t > 3.2 || app.calm) return;
    const tints = [Pal.mustard, Pal.mint, Pal.gum, Pal.blue, Pal.tomato, Pal.white];
    for (var i = 0; i < 46; i++) {
      final a = noise(i, 1) * math.pi * 2;
      final v = 260 + noise(i, 2) * 620;
      final drag = (1 - math.exp(-t * 2.4)) / 2.4;
      final p = Offset(s.width / 2 + math.cos(a) * v * drag, s.height * .42 + math.sin(a) * v * drag + 260 * t * t * .5);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(t * 6 + i);
      canvas.scale(1, math.cos(t * 9 + i));
      final r = Rect.fromCenter(center: Offset.zero, width: 15, height: 10);
      canvas.drawRect(r, Paint()..color = tints[i % 6].withValues(alpha: (3.2 - t).clamp(0, 1)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_BurstPainter o) => o.since != since;
}

/// Preuve de l'entraînement.
Finding trainingBill() => Finding({
  'id': 'bill',
  'name': '',
  'title': tr('Ticket de caisse', 'Receipt'),
  'text': tr('« 1 FRIGO. Taille : frigo. Couleur : frigo. Garantie 2 ans. »', '“1 FRIDGE. Size: fridge. Colour: fridge. 2-year warranty.”'),
});

/// Bandeau qui défile.
class Marquee extends StatefulWidget {
  const Marquee(this.text, {super.key, this.height = 34, this.size = 16, this.seconds = 14});
  final String text;
  final double height, size;
  final int seconds;
  @override
  State<Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<Marquee> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Duration(seconds: widget.seconds));
  @override
  void initState() {
    super.initState();
    if (!app.calm) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: widget.height,
    child: LayoutBuilder(
      builder: (context, box) {
        final style = T.type(widget.size, bold: true);
        final tp = TextPainter(text: TextSpan(text: widget.text, style: style), textDirection: TextDirection.ltr)..layout();
        final w = tp.width;
        tp.dispose();
        final n = math.max(2, (box.maxWidth / w).ceil() + 1);
        return ClipRect(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Transform.translate(offset: Offset(-w * _c.value, 0), child: child),
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              maxWidth: double.infinity,
              child: Row(children: [for (var i = 0; i < n; i++) ExcludeSemantics(excluding: i > 0, child: Text(widget.text, style: style, softWrap: false))]),
            ),
          ),
        );
      },
    ),
  );
}

/// Ruban de police en travers du décor.
class PoliceTape extends StatelessWidget {
  const PoliceTape({super.key, this.angle = 0});
  final double angle;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.rotate(
      angle: angle,
      child: Transform.scale(
        scaleX: 1.06,
        child: Container(
          decoration: const BoxDecoration(
            color: Pal.mustard,
            border: Border.symmetric(horizontal: BorderSide(color: Pal.ink, width: 5)),
          ),
          child: Marquee(tr('SCÈNE DE CRIME  •  NE RIEN LÉCHER  •  ', 'CRIME SCENE  •  DO NOT LICK  •  '), height: 40, size: 21, seconds: 16),
        ),
      ),
    ),
  );
}
