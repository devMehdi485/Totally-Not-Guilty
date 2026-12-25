import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Ink;

import '../core/app.dart';
import '../core/audio.dart';
import '../core/voice.dart';
import '../ui/bits.dart';
import '../ui/clock.dart';
import '../ui/kit.dart';

/// Entraînement en 30 secondes : un frigo jure qu'il n'est pas un frigo.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.again = false});

  /// Vrai si on revoit l'entraînement depuis les réglages.
  final bool again;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  bool _slam = false;
  double _burst = -10;

  late final _fredo = app.catalog!.caseOf('cereal').suspect('fredo');

  String get _line => switch (_step) {
    0 => tr('Bonjour. Je suis un monsieur tout à fait normal. Pas du tout un frigo.', 'Hello. I am a perfectly normal gentleman. Definitely not a fridge.'),
    1 => tr('Moi, un frigo ? Ha ! Ha. Je suis juste… très blanc. Et très froid. Comme tout le monde.', 'Me, a fridge? Ha! Ha. I’m just… very square. And very cold. Like everybody.'),
    _ => tr('D’ACCORD ! JE SUIS UN FRIGO ! J’AI DES YAOURTS À L’INTÉRIEUR ! DES YAOURTS, INSPECTEUR !', 'FINE! I’M A FRIDGE! I HAVE YOGURTS INSIDE ME! YOGURTS, DETECTIVE!'),
  };

  @override
  void initState() {
    super.initState();
    audio.music('grill');
  }

  @override
  void dispose() {
    unawaited(voice.cancelListening());
    unawaited(voice.hush());
    super.dispose();
  }

  Future<void> _ask() async {
    if (voice.listening) return voice.stopListening();
    final ok = await voice.listen((_) => _answer());
    if (!ok) _answer();
  }

  void _answer() {
    if (!mounted || _step != 0) return;
    setState(() => _step = 1);
    unawaited(voice.say(_fredo, _line));
  }

  Future<void> _mytho() async {
    if (_slam) return;
    await voice.hush();
    audio.play('slam');
    app.buzz(2);
    setState(() => _slam = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    audio.play('scream');
    setState(() {
      _slam = false;
      _step = 2;
      _burst = Clock.now;
    });
    unawaited(voice.say(_fredo, _line, scream: true));
  }

  void _finish() {
    app.update(() => app.onboarded = true);
    // Au premier lancement, l'écran de démarrage enchaîne tout seul sur l'accueil.
    if (widget.again) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final hint = switch (_step) {
      0 => tr('1. Pose-lui une question, à voix haute.', '1. Ask a question, out loud.'),
      1 => tr('2. Il ment, et tu as une preuve. Claque-la sur la table !', '2. That’s a lie, and you have evidence. Slam it!'),
      _ => tr('3. Trouve qui ment, puis crie « COUPABLE ! ».', '3. Find the liar, then shout “GUILTY!”.'),
    };
    return Scaffold(
      backgroundColor: const Color(0xFF38C6C0),
      body: LineupWall(
        color: const Color(0xFF2FB3AD),
        child: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    child: Row(
                      children: [
                        Expanded(child: InkTitle(tr('Entraînement', 'Training'), size: wide ? 44 : 30, align: Alignment.centerLeft)),
                        InkButton(tr('Passer', 'Skip'), size: BtnSize.small, color: Pal.paper, onTap: _finish),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: math.min(700, MediaQuery.sizeOf(context).width - 28)),
                    child: Bubble(child: Typed(_line, style: T.body(wide ? 25 : 19, weight: 600), align: TextAlign.center)),
                  ),
                  Expanded(
                    child: SuspectView(
                      'fredo',
                      mood: const [Mood.smug, Mood.nervous, Mood.panic][_step],
                      stress: const [.1, .62, .9][_step],
                      cracked: _step == 2 && Clock.now - _burst < 4,
                      mouth: () => voice.mouth('fredo'),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    color: Pal.paper,
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 18 + MediaQuery.paddingOf(context).bottom),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: Column(
                          children: [
                            Text(hint, style: T.shout(wide ? 25 : 21), textAlign: TextAlign.center),
                            const SizedBox(height: 14),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: KeyedSubtree(
                                key: ValueKey(_step),
                                child: switch (_step) {
                                  0 => ListenableBuilder(
                                    listenable: voice,
                                    builder: (context, _) => Column(
                                      children: [
                                        InkButton(
                                          voice.listening ? (voice.heard.isEmpty ? tr('Je t’écoute…', 'Listening…') : voice.heard) : tr('Parler', 'Speak'),
                                          icon: voice.listening ? Glyph.stop : Glyph.mic,
                                          size: BtnSize.big,
                                          color: voice.listening ? Pal.tomato : Pal.mustard,
                                          onTap: _ask,
                                        ),
                                        const SizedBox(height: 12),
                                        InkButton(tr('« T’es un frigo ? »', '“Are you a fridge?”'), size: BtnSize.small, color: Pal.white, onTap: _answer),
                                      ],
                                    ),
                                  ),
                                  1 => Column(
                                    children: [
                                      EvidenceCard(
                                        _bill,
                                        number: 1,
                                        compact: true,
                                      ),
                                      const SizedBox(height: 14),
                                      InkButton(tr('MYTHO !', 'CAP!'), icon: Glyph.bolt, size: BtnSize.big, color: Pal.tomato, sound: null, onTap: _mytho),
                                    ],
                                  ),
                                  _ => InkButton(tr('J’ai compris, chef !', 'Got it, chief!'), icon: Glyph.check, size: BtnSize.big, color: Pal.mint, onTap: _finish),
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_step == 2) Positioned.fill(child: Burst(since: _burst)),
            if (_slam)
              Positioned.fill(
                child: ColoredBox(
                  color: Pal.tomato,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 2.6, end: 1),
                      duration: const Duration(milliseconds: 180),
                      builder: (context, v, child) => Transform.scale(scale: v, child: child),
                      child: InkTitle(tr('MYTHO !', 'CAP!'), size: wide ? 190 : 88),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  late final _bill = trainingBill();
}
