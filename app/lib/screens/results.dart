import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Ink;

import '../art/trial.dart';
import '../core/api.dart';
import '../core/app.dart';
import '../core/audio.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/share.dart';
import '../ui/clock.dart';
import '../ui/kit.dart';
import 'cases.dart';
import 'shop.dart';
import 'trial.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen(this.s, {super.key, required this.quote});
  final Session s;
  final String quote;
  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  late final Verdict v = widget.s.game.verdict!;
  late final CaseInfo info = widget.s.info;
  late final TrialShow show = showOf(widget.s, quote: widget.quote);
  double? _progress;
  SharedFile? _clip;

  @override
  void initState() {
    super.initState();
    audio.music('menu');
    Timer(const Duration(milliseconds: 700), () => audio.play('stamp', .8));
  }

  String get _text => v.report;

  Future<void> _image() async {
    final f = await makePoster(show);
    app.track('share_image');
    await _send(f);
  }

  Future<void> _send(SharedFile f) async {
    final opened = await shareBytes(f, _text);
    if (!mounted || opened) return;
    await showSheet<void>(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('C’est dans tes téléchargements !', 'It’s in your downloads!'), style: T.shout(24), textAlign: TextAlign.center),
          const SizedBox(height: 10),
          Text(tr('Ouvre TikTok ou WhatsApp et ajoute le fichier. Le texte est prêt à coller.', 'Open TikTok or WhatsApp and add the file. The caption is ready to paste.'), style: T.body(16), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          InkButton(tr('Copier le texte', 'Copy the caption'), color: Pal.mustard, onTap: () => _copy(context)),
          const SizedBox(height: 10),
          InkButton('WhatsApp', icon: Glyph.phone, color: Pal.mint, onTap: () => openWhatsApp(_text)),
        ],
      ),
    );
  }

  void _copy(BuildContext context) {
    Clipboard.setData(ClipboardData(text: _text));
    app.track('share_text');
    toast(context, tr('Copié, sans spoiler. Va semer la discorde.', 'Copied, spoiler-free. Go cause drama.'), color: Pal.mint, fg: Pal.ink);
  }

  Future<void> _film() async {
    if (_clip != null) return _send(_clip!);
    setState(() => _progress = 0);
    final f = await makeClip(show, onProgress: (p) {
      if (mounted) setState(() => _progress = p);
    });
    if (!mounted) return;
    setState(() {
      _progress = null;
      _clip = f;
    });
    if (f == null) {
      toast(context, tr('Ton appareil ne sait pas filmer. Voilà l’image à la place !', 'Your device can’t film this. Here’s the picture instead!'));
      return _image();
    }
    app.track('share_clip');
    // Un navigateur n'ouvre le partage que juste après un clic : on redemande.
    await showSheet<void>(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr('Clip en boîte !', 'That’s a wrap!'), style: T.shout(28)),
          const SizedBox(height: 14),
          InkButton(tr('Envoyer mon clip', 'Send my clip'), icon: Glyph.share, color: Pal.tomato, onTap: () {
            Navigator.pop(context);
            unawaited(_send(f));
          }),
        ],
      ),
    );
  }

  Future<void> _replay() async {
    try {
      final s = await Session.start(caseId: info.id);
      if (mounted) launchGame(context, s, briefing: false);
    } on ApiError catch (e) {
      if (mounted) toast(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final poster = _Poster(show, progress: _progress);
    final share = _shareButtons();
    final facts = _facts(context);
    return PopScope(
      canPop: true,
      child: GamePage(
        title: v.correct ? tr('Affaire classée !', 'Case closed!') : tr('Erreur judiciaire !', 'Wrong one!'),
        color: v.correct ? Pal.blue : const Color(0xFF158A6C),
        maxWidth: 1280,
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 8, 24),
                    child: AspectRatio(aspectRatio: 9 / 16, child: poster),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 24, 28),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [share, const SizedBox(height: 18), ...facts]),
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 30),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .58),
                      child: AspectRatio(aspectRatio: 9 / 16, child: poster),
                    ),
                  ),
                  const SizedBox(height: 16),
                  share,
                  const SizedBox(height: 18),
                  ...facts,
                ],
              ),
      ),
    );
  }

  Widget _shareButtons() {
    final filming = _progress != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (clipSupported)
          InkButton(
            filming ? tr('Ça tourne… ${(_progress! * 100).round()} %', 'Rolling… ${(_progress! * 100).round()}%') : tr('Partager le clip', 'Share the clip'),
            icon: Glyph.film,
            color: Pal.tomato,
            size: BtnSize.big,
            expand: true,
            busy: filming,
            onTap: _film,
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: InkButton(tr('L’image', 'Picture'), icon: Glyph.image, onTap: filming ? null : _image),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Builder(
                builder: (context) => InkButton(tr('Le résumé', 'Recap'), icon: Glyph.share, color: Pal.gum, onTap: () => _copy(context)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _facts(BuildContext context) {
    final culprit = info.suspect(v.culprit);
    final solved = app.me?.solved[info.id]?.length ?? 0;
    final proof = info.spots.firstWhere((x) => x.id == v.evidence).name;
    final next = app.catalog!.cases.where((c) => c.id != info.id && (app.me?.solved[c.id]?.isEmpty ?? true)).firstOrNull;
    return [
      InkBox(
        child: Row(
          children: [
            Column(
              children: [
                Text(tr('Rang', 'Rank'), style: T.body(15, weight: 700)),
                Text(v.rank, style: T.shout(76, color: v.correct ? Pal.tomato : Pal.ink)),
              ],
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: v.score),
                    duration: const Duration(milliseconds: 1100),
                    builder: (context, n, _) => Text(tr('$n points', '$n points'), style: T.shout(28)),
                  ),
                  const SizedBox(height: 6),
                  _Check(v.correct, tr('Bon coupable', 'Right culprit')),
                  _Check(v.motiveOk, tr('Bon mobile', 'Right motive')),
                  _Check(v.evidenceOk, tr('Bonne preuve', 'Right evidence')),
                  const SizedBox(height: 4),
                  Text('+${v.xp} XP', style: T.body(16, weight: 800)),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      InkBox(
        color: Pal.cream,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Ce qui s’est VRAIMENT passé', 'What REALLY happened'), style: T.shout(22)),
            const SizedBox(height: 10),
            Text(v.story, style: T.type(17, height: 1.4)),
            const SizedBox(height: 12),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: tr('Coupable : ', 'Culprit: '), style: T.body(16, weight: 800)),
                  TextSpan(text: '${culprit.name}\n'),
                  TextSpan(text: tr('Mobile : ', 'Motive: '), style: T.body(16, weight: 800)),
                  TextSpan(text: '${v.motive}\n'),
                  TextSpan(text: tr('Preuve clé : ', 'Key evidence: '), style: T.body(16, weight: 800)),
                  TextSpan(text: proof),
                ],
              ),
              style: T.body(16, height: 1.45),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      InkBox(
        color: Pal.gum,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              solved >= info.truths ? tr('Les ${info.truths} vérités trouvées !', 'All ${info.truths} truths found!') : tr('$solved vérité${solved > 1 ? 's' : ''} sur ${info.truths}', '$solved of ${info.truths} truths'),
              style: T.shout(22),
            ),
            const SizedBox(height: 6),
            Text(
              solved >= info.truths
                  ? tr('Respect. Même les coupables applaudissent.', 'Respect. Even the culprits are clapping.')
                  : tr('Rejoue : le coupable, les alibis et les preuves changent.', 'Replay: the culprit, the alibis and the evidence all change.'),
              style: T.body(16),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                if (!widget.s.game.daily || app.unlockedCase(info)) InkButton(tr('Rejouer cette affaire', 'Replay this case'), icon: Glyph.refresh, onTap: _replay),
                InkButton(tr('Autre affaire', 'Another case'), color: Pal.paper, onTap: () => Navigator.of(context).pushReplacement(irisRoute(const CasesScreen()))),
              ],
            ),
          ],
        ),
      ),
      if (next != null && !app.unlockedCase(next)) ...[
        const SizedBox(height: 14),
        InkBox(
          color: Pal.mustard,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(borderRadius: BorderRadius.circular(14), child: AspectRatio(aspectRatio: 2.1, child: FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 640, height: 400, child: SceneView(next.id))))),
              const SizedBox(height: 12),
              Text(next.title, style: T.shout(24)),
              Text(next.hook, style: T.body(16)),
              const SizedBox(height: 12),
              InkButton(tr('Débloquer', 'Unlock'), icon: Glyph.lock, color: Pal.paper, onTap: () => Navigator.of(context).push(irisRoute(const ShopScreen()))),
            ],
          ),
        ),
      ],
    ];
  }
}

class _Check extends StatelessWidget {
  const _Check(this.ok, this.text);
  final bool ok;
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Row(
      children: [
        InkIcon(ok ? Glyph.check : Glyph.close, size: 18, color: ok ? const Color(0xFF0E8F6C) : const Color(0xFFC92A18)),
        const SizedBox(width: 8),
        Text(text, style: T.body(16, weight: 600)),
      ],
    ),
  );
}

/// Aperçu animé du clip, en boucle.
class _Poster extends StatelessWidget {
  const _Poster(this.show, {this.progress});
  final TrialShow show;
  final double? progress;
  @override
  Widget build(BuildContext context) => Semantics(
    label: tr('Aperçu du clip à partager', 'Preview of the clip to share'),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(width: 6, color: Pal.paper),
        boxShadow: const [BoxShadow(color: Color(0x6617132B), offset: Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        // Pendant le tournage, l'aperçu s'arrête : toute la puissance va au clip.
        child: CustomPaint(painter: _PosterPainter(show, live: progress == null && !app.calm), child: const SizedBox.expand()),
      ),
    ),
  );
}

class _PosterPainter extends CustomPainter {
  _PosterPainter(this.show, {required this.live}) : super(repaint: live ? Clock.fast : null);
  final TrialShow show;
  final bool live;
  static double? _start;
  @override
  void paint(Canvas canvas, Size size) {
    if (!live) return paintPoster(canvas, size, show);
    final t0 = _start ??= Clock.now;
    paintClip(canvas, size, show, (Clock.now - t0 + clipSweep) % clipLength);
  }

  @override
  bool shouldRepaint(_PosterPainter o) => o.live != live || o.show != show;
}
