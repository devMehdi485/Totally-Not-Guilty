import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Ink;

import '../art/scenes.dart';
import '../art/suspects.dart';
import '../core/app.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/voice.dart';
import '../ui/bits.dart';
import '../ui/kit.dart';
import 'grill.dart';
import 'streamer.dart';
import 'trial.dart';

/// Le cœur du jeu : fouiller, interroger, accuser.
class PlayScreen extends StatefulWidget {
  const PlayScreen(this.session, {super.key});
  final Session session;
  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  Session get s => widget.session;
  bool _grill = false;
  final _keys = FocusNode();
  final _grillKey = GlobalKey<GrillState>();
  late final stream = StreamDesk(s);

  @override
  void initState() {
    super.initState();
    audio.music('scene');
    // Reprise d'une partie du jour déjà jugée.
    if (s.over) WidgetsBinding.instance.addPostFrameCallback((_) => openResults(context, s));
  }

  @override
  void dispose() {
    _keys.dispose();
    stream.dispose();
    s.dispose();
    audio.music('menu');
    super.dispose();
  }

  void _show(bool grill, [String? suspect]) {
    setState(() => _grill = grill);
    audio.music(grill ? 'grill' : 'scene');
    if (grill) {
      unawaited(s.seat(suspect ?? s.current ?? s.info.suspects.first.id));
    } else {
      voice.hush();
    }
  }

  Future<void> _search(Named spot) async {
    final known = s.game.has(spot.id);
    try {
      final f = await s.search(spot.id);
      if (!mounted) return;
      audio.play('clue');
      app.buzz(1);
      await showSheet<void>(context, color: Pal.mustard, (context) => _FoundSheet(f, number: s.info.spots.indexOf(spot) + 1, spot: spot.name, fresh: !known));
      if (mounted && !known && s.game.found.length == s.info.spots.length) {
        toast(context, tr('Tu as tout fouillé ! Aux suspects, maintenant.', 'You’ve searched everything! Suspects next.'), color: Pal.mint, fg: Pal.ink);
      }
    } catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  void _notebook() => showSheet<void>(context, maxWidth: 620, (context) => Notebook(s, scroll: false));

  Future<void> _accuse() async {
    voice.hush();
    final opened = s.game.suspects.where((x) => x.opened).length;
    if (opened < 3 || s.game.found.length < 3) {
      final go = await showSheet<bool>(
        context,
        (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tr('Déjà ? Sûr ?', 'Already? Really?'), style: T.shout(28)),
            const SizedBox(height: 10),
            Text(
              tr('${s.game.found.length} indices sur ${s.info.spots.length}, $opened suspects vus sur 3. Accuser au pif, c’est un style. Mais ça se finit souvent mal.', '${s.game.found.length} of ${s.info.spots.length} clues, $opened of 3 suspects seen. Guessing is a style. It rarely ends well.'),
              style: T.body(17),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                InkButton(tr('Continuer l’enquête', 'Keep digging'), onTap: () => Navigator.pop(context, false)),
                InkButton(tr('J’accuse quand même', 'Accuse anyway'), color: Pal.tomato, onTap: () => Navigator.pop(context, true)),
              ],
            ),
          ],
        ),
      );
      if (go != true || !mounted) return;
    }
    unawaited(Navigator.of(context).push(irisRoute(TrialScreen(s, stream: stream))));
  }

  Future<bool> _confirmQuit() async {
    final quit = await showSheet<bool>(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr('Tu abandonnes l’enquête ?', 'Dropping the case?'), style: T.shout(26), textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text(tr('Le coupable va fêter ça avec un gâteau.', 'The culprit will celebrate with cake.'), style: T.body(17)),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              InkButton(tr('Je reste', 'I’m staying'), onTap: () => Navigator.pop(context, false)),
              InkButton(tr('Quitter', 'Leave'), color: Pal.tomato, onTap: () => Navigator.pop(context, true)),
            ],
          ),
        ],
      ),
    );
    return quit == true;
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent || FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final digit = [LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3].indexOf(k);
    if (digit >= 0) {
      _show(true, s.info.suspects[digit].id);
    } else if (k == LogicalKeyboardKey.keyS) {
      _show(!_grill);
    } else if (_grill && k == LogicalKeyboardKey.keyM) {
      _grillKey.currentState?.mytho();
    } else if (_grill && k == LogicalKeyboardKey.keyV) {
      _grillKey.currentState?.toggleMic();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (done, _) async {
      if (done) return;
      if (_grill && !isWide(context)) return _show(false);
      if (await _confirmQuit() && context.mounted) Navigator.pop(context);
    },
    child: Focus(
      focusNode: _keys,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: Pal.ink,
        body: ListenableBuilder(listenable: Listenable.merge([s, app]), builder: (context, _) => isWide(context) ? _wide(context) : _tall(context)),
      ),
    ),
  );

  // --- Téléphone ------------------------------------------------------------------

  Widget _tall(BuildContext context) => SafeArea(
    child: Column(
      children: [
        _TopBar(s, onQuit: () => Navigator.maybePop(context), onNotebook: _notebook),
        Expanded(child: _grill ? Grill(s, key: _grillKey, onAccuse: _accuse) : CrimeScene(s, onSearch: _search)),
        if (MediaQuery.viewInsetsOf(context).bottom == 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: _NavButton(Glyph.search, tr('Scène', 'Scene'), selected: !_grill, onTap: () => _show(false)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NavButton(Glyph.people, tr('Suspects', 'Suspects'), selected: _grill, onTap: () => _show(true)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _NavButton(Glyph.gavel, tr('Accuser', 'Accuse'), color: Pal.tomato, onTap: _accuse),
                ),
              ],
            ),
          ),
      ],
    ),
  );

  // --- Plateau PC ------------------------------------------------------------------

  Widget _wide(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final side = (w * .2).clamp(230.0, 330.0);
    final live = app.streamer;
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: side,
            child: _LeftDesk(s, scene: !_grill, onScene: () => _show(false), onSuspect: (id) => _show(true, id), onAccuse: _accuse, onQuit: () => Navigator.maybePop(context)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: Pal.paper, width: 5),
                ),
                child: _grill ? Grill(s, key: _grillKey, onAccuse: _accuse, wide: true) : CrimeScene(s, onSearch: _search, wide: true),
              ),
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(width: side * 1.18, child: live ? StreamerColumn(stream, s) : _RightDesk(s)),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton(this.icon, this.text, {required this.onTap, this.selected = false, this.color = Pal.paper});
  final Glyph icon;
  final String text;
  final VoidCallback onTap;
  final bool selected;
  final Color color;
  @override
  Widget build(BuildContext context) => Squish(
    onTap: onTap,
    selected: selected,
    label: text,
    builder: (context, hover, press) => InkBox(
      color: selected ? Pal.mustard : color,
      border: Pal.ink,
      lift: 3 * (1 - press),
      radius: 16,
      stroke: 3,
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 9),
      child: SizedBox(
        height: 22,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              InkIcon(icon, size: 21),
              const SizedBox(width: 6),
              Text(text, style: T.shout(16), maxLines: 1),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar(this.s, {required this.onQuit, required this.onNotebook});
  final Session s;
  final VoidCallback onQuit, onNotebook;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
    child: Row(
      children: [
        RoundButton(Glyph.back, label: tr('Quitter', 'Leave'), onTap: onQuit, size: 42),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.info.title, style: T.shout(17, color: Pal.paper), maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 5),
              Row(
                children: [
                  InkIcon(Glyph.mic, size: 15, color: Pal.paper),
                  const SizedBox(width: 6),
                  QuestionPips(left: s.game.questionsLeft, max: s.game.maxQuestions),
                ],
              ),
            ],
          ),
        ),
        RoundButton(Glyph.book, label: tr('Carnet', 'Notebook'), onTap: onNotebook, size: 42, badge: s.game.found.length, color: Pal.mustard),
      ],
    ),
  );
}

class _LeftDesk extends StatelessWidget {
  const _LeftDesk(this.s, {required this.scene, required this.onScene, required this.onSuspect, required this.onAccuse, required this.onQuit});
  final Session s;
  final bool scene;
  final VoidCallback onScene, onAccuse, onQuit;
  final ValueChanged<String> onSuspect;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          RoundButton(Glyph.back, label: tr('Quitter', 'Leave'), onTap: onQuit, size: 42),
          const SizedBox(width: 10),
          Expanded(child: Text(s.info.title, style: T.shout(20, color: Pal.paper), maxLines: 2, overflow: TextOverflow.ellipsis)),
        ],
      ),
      const SizedBox(height: 12),
      Expanded(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Squish(
                onTap: onScene,
                selected: scene,
                label: tr('Scène de crime', 'Crime scene'),
                builder: (context, hover, press) => InkBox(
                  color: scene ? Pal.mustard : (hover ? Pal.white : Pal.paper),
                  radius: 18,
                  stroke: scene ? 4 : 3,
                  lift: 4 * (1 - press),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(aspectRatio: 2.3, child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 320, height: 200, child: SceneView(s.info.id, live: false)))),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: Text(tr('Scène de crime', 'Crime scene'), style: T.shout(18))),
                          Tag('${s.game.found.length}/${s.info.spots.length}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              for (final p in s.info.suspects)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SuspectTab(info: p, state: s.game.suspect(p.id), selected: !scene && s.current == p.id, wide: true, onTap: () => onSuspect(p.id)),
                ),
              if (s.game.twist.id != 'normal') _TwistNote(s.game.twist),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      InkBox(
        color: Pal.night,
        border: Pal.paper,
        lift: 0,
        stroke: 2.5,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(tr('${s.game.questionsLeft} questions restantes', '${s.game.questionsLeft} questions left'), style: T.body(15, color: Pal.paper, weight: 700)),
            const SizedBox(height: 8),
            FittedBox(child: QuestionPips(left: s.game.questionsLeft, max: s.game.maxQuestions, size: 18)),
          ],
        ),
      ),
      const SizedBox(height: 10),
      InkButton(tr('Accuser !', 'Accuse!'), icon: Glyph.gavel, color: Pal.tomato, expand: true, onTap: onAccuse),
    ],
  );
}

class _TwistNote extends StatelessWidget {
  const _TwistNote(this.t);
  final TwistInfo t;
  @override
  Widget build(BuildContext context) => InkBox(
    color: Pal.gum,
    radius: 16,
    lift: 3,
    stroke: 3,
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        const InkIcon(Glyph.dice, size: 26),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(t.name, style: T.shout(16)), const SizedBox(height: 2), Text(t.text, style: T.body(13, height: 1.2))],
          ),
        ),
      ],
    ),
  );
}

class _RightDesk extends StatefulWidget {
  const _RightDesk(this.s);
  final Session s;
  @override
  State<_RightDesk> createState() => _RightDeskState();
}

class _RightDeskState extends State<_RightDesk> {
  bool _log = false;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          for (final (v, icon, text) in [(false, Glyph.book, tr('Carnet', 'Notebook')), (true, Glyph.keyboard, tr('Procès-verbal', 'Transcript'))]) ...[
            Expanded(child: _NavButton(icon, text, selected: _log == v, onTap: () => setState(() => _log = v))),
            if (!v) const SizedBox(width: 8),
          ],
        ],
      ),
      const SizedBox(height: 10),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: ColoredBox(color: Pal.paper, child: _log ? Transcript(widget.s) : Notebook(widget.s)),
        ),
      ),
    ],
  );
}

/// Tout ce qui s'est dit, façon procès-verbal.
class Transcript extends StatelessWidget {
  const Transcript(this.s, {super.key});
  final Session s;
  @override
  Widget build(BuildContext context) {
    final lines = [
      for (final p in s.info.suspects)
        for (final l in s.game.suspect(p.id).log) (p, l),
    ];
    if (lines.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(tr('Personne n’a encore rien dit. Louche.', 'Nobody has said anything yet. Suspicious.'), style: T.type(16), textAlign: TextAlign.center)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: lines.length,
      itemBuilder: (context, i) {
        final (p, l) = lines[i];
        final head = i == 0 || lines[i - 1].$1.id != p.id;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (head) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 14, bottom: 8), child: Tag(p.name, color: suspectColors[p.id]!, fg: Pal.ink, size: 14)),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('${l.mine ? tr('MOI', 'ME') : p.name.toUpperCase()} : ${l.text}', style: T.type(14.5, bold: l.mine)),
            ),
          ],
        );
      },
    );
  }
}

class _FoundSheet extends StatelessWidget {
  const _FoundSheet(this.f, {required this.number, required this.spot, required this.fresh});
  final Finding f;
  final int number;
  final String spot;
  final bool fresh;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text(spot, style: T.shout(22))),
          if (fresh) Tag(tr('NOUVEAU', 'NEW'), color: Pal.tomato, fg: Pal.ink),
        ],
      ),
      const SizedBox(height: 14),
      Transform.rotate(angle: -.012, child: EvidenceCard(f, number: number)),
      const SizedBox(height: 16),
      InkButton(tr('Dans le carnet !', 'Into the notebook!'), icon: Glyph.book, color: Pal.paper, onTap: () => Navigator.pop(context)),
    ],
  );
}

// --- Scène de crime -------------------------------------------------------------------

class CrimeScene extends StatefulWidget {
  const CrimeScene(this.s, {super.key, required this.onSearch, this.wide = false});
  final Session s;
  final ValueChanged<Named> onSearch;
  final bool wide;
  @override
  State<CrimeScene> createState() => _CrimeSceneState();
}

class _CrimeSceneState extends State<CrimeScene> {
  final _scroll = ScrollController();
  bool _placed = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final art = scenes[widget.s.info.id]!;
    return LayoutBuilder(
      builder: (context, box) {
        const ratio = 1.6;
        final fit = widget.wide;
        final h = fit ? math.min(box.maxHeight, box.maxWidth / ratio) : box.maxHeight;
        final w = fit ? h * ratio : math.max(h * ratio, box.maxWidth);
        final view = SizedBox(
          width: w,
          height: w / ratio,
          child: Stack(
            children: [
              Positioned.fill(child: SceneView(widget.s.info.id)),
              for (final (i, spot) in widget.s.info.spots.indexed)
                Positioned.fromRect(
                  rect: Rect.fromLTRB(art.spots[spot.id]!.left / 1600 * w, art.spots[spot.id]!.top / 1000 * w / ratio, art.spots[spot.id]!.right / 1600 * w, art.spots[spot.id]!.bottom / 1000 * w / ratio),
                  child: _Spot(name: spot.name, number: i + 1, found: widget.s.game.has(spot.id), onTap: () => widget.onSearch(spot)),
                ),
            ],
          ),
        );
        final hint = Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: IgnorePointer(
            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 400),
                opacity: widget.s.game.found.isEmpty ? 1 : 0,
                child: Tag(fit ? tr('Clique sur tout ce qui te regarde bizarrement', 'Click anything that looks at you funny') : tr('Glisse, puis touche ce qui te regarde bizarrement', 'Swipe, then tap whatever looks at you funny'), size: 15),
              ),
            ),
          ),
        );
        if (fit) {
          return Stack(
            children: [
              // Le décor déborde en flou de couleur autour de l'image, sur les écrans très larges.
              Positioned.fill(child: LineupWall(color: Color.lerp(art.color, Pal.ink, .35)!, numbers: false)),
              Center(child: view),
              if (box.maxHeight - h > 90) ...[
                Positioned(left: 0, right: 0, top: (box.maxHeight - h) / 2 - 26, child: const PoliceTape(angle: -.014)),
                Positioned(left: 0, right: 0, bottom: (box.maxHeight - h) / 2 - 26, child: const PoliceTape(angle: .012)),
              ],
              hint,
            ],
          );
        }
        if (!_placed) {
          _placed = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent / 2);
          });
        }
        return Stack(
          children: [
            Positioned.fill(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false, dragDevices: PointerDeviceKind.values.toSet()),
                child: SingleChildScrollView(controller: _scroll, scrollDirection: Axis.horizontal, physics: const ClampingScrollPhysics(), child: view),
              ),
            ),
            hint,
          ],
        );
      },
    );
  }
}

class _Spot extends StatefulWidget {
  const _Spot({required this.name, required this.number, required this.found, required this.onTap});
  final String name;
  final int number;
  final bool found;
  final VoidCallback onTap;
  @override
  State<_Spot> createState() => _SpotState();
}

class _SpotState extends State<_Spot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void initState() {
    super.initState();
    if (!app.calm) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Squish(
    onTap: widget.onTap,
    sound: 'whoosh',
    label: widget.name,
    builder: (context, hover, press) => Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              color: hover ? Pal.white.withValues(alpha: .22) : Colors.transparent,
              border: Border.all(color: hover ? Pal.white : Colors.transparent, width: 4),
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, child) => Transform.translate(offset: Offset(0, widget.found ? 0 : -7 * Curves.easeInOut.transform(_c.value)), child: child),
            child: EvidenceTent(widget.number, size: 42, done: widget.found),
          ),
        ),
        if (hover)
          Positioned(
            left: -40,
            right: -40,
            bottom: -14,
            child: IgnorePointer(child: Center(child: Tag(widget.name, size: 15))),
          ),
      ],
    ),
  );
}
