import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Ink;

import 'core/app.dart';
import 'core/audio.dart';
import 'core/payments.dart';
import 'screens/home.dart';
import 'screens/onboarding.dart';
import 'ui/kit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final f in ['bagelfatone', 'gabarito', 'courierprime']) {
      yield LicenseEntryWithLineBreaks([f], await rootBundle.loadString('assets/fonts/OFL-$f.txt'));
    }
  });
  runApp(const TotallyNotGuilty());
  unawaited(app.boot());
}

class TotallyNotGuilty extends StatefulWidget {
  const TotallyNotGuilty({super.key});
  @override
  State<TotallyNotGuilty> createState() => _TotallyNotGuiltyState();
}

class _TotallyNotGuiltyState extends State<TotallyNotGuilty> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) audio.pauseAll();
    if (state == AppLifecycleState.resumed) audio.resumeAll();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerHover: (e) => pointer.value = e.position,
    onPointerDown: (e) {
      pointer.value = e.position;
      audio.unlock();
    },
    onPointerMove: (e) => pointer.value = e.position,
    // Au doigt, les yeux arrêtent de suivre quand on relâche.
    onPointerUp: (e) => pointer.value = e.kind == PointerDeviceKind.mouse ? e.position : null,
    child: MaterialApp(
      title: 'Totally Not Guilty',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Gabarito',
        colorScheme: ColorScheme.fromSeed(seedColor: Pal.blue, primary: Pal.ink, surface: Pal.paper),
        scaffoldBackgroundColor: Pal.blue,
        tooltipTheme: TooltipThemeData(
          decoration: BoxDecoration(color: Pal.ink, borderRadius: BorderRadius.circular(10)),
          textStyle: T.body(14, color: Pal.paper, weight: 600),
          waitDuration: const Duration(milliseconds: 500),
        ),
        textSelectionTheme: TextSelectionThemeData(selectionColor: Pal.mustard.withValues(alpha: .6), selectionHandleColor: Pal.tomato),
      ),
      builder: (context, child) => BigScreen(child: child!),
      home: const _Gate(),
    ),
  );
}

/// Écran de démarrage : charge la session, propose de réessayer si le serveur dort.
class _Gate extends StatefulWidget {
  const _Gate();
  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  bool _slow = false, _back = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 4), () => setState(() => _slow = true));
    app.addListener(_check);
  }

  @override
  void dispose() {
    _timer?.cancel();
    app.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted || !app.ready || _back) return;
    final paid = kIsWeb ? Uri.base.queryParameters['paid'] : null;
    if (paid != null) {
      _back = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _payday(paid == '1'));
    }
  }

  Future<void> _payday(bool ok) async {
    if (!mounted) return;
    if (!ok) return toast(context, tr('Paiement annulé. Rien n’a été débité.', 'Payment cancelled. You weren’t charged.'));
    toast(context, tr('Merci ! On ouvre le dossier…', 'Thank you! Opening the file…'), color: Pal.mint, fg: Pal.ink);
    final done = await payments.settle();
    if (!mounted) return;
    if (done) audio.play('unlock');
    toast(context, done ? tr('Débloqué ! Les suspects tremblent déjà.', 'Unlocked! The suspects are already shaking.') : tr('Le paiement est en cours de validation. Le dossier s’ouvrira tout seul.', 'Your payment is being confirmed. The file will open by itself.'), color: Pal.mint, fg: Pal.ink);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      if (app.ready) return app.onboarded ? const HomeScreen() : const OnboardingScreen();
      final failed = app.bootError != null;
      return Scaffold(
        backgroundColor: Pal.blue,
        body: LineupWall(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LogoView(width: MediaQuery.sizeOf(context).shortestSide * .72),
                  const SizedBox(height: 30),
                  if (!failed) const SizedBox(width: 130, height: 60, child: GooglyLoader()),
                  if (failed) ...[
                    Text(tr('Le commissariat ne répond pas.', 'The station isn’t answering.'), style: T.shout(24, color: Pal.white), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    InkButton(tr('Réessayer', 'Try again'), icon: Glyph.refresh, onTap: app.connect),
                  ] else if (_slow) ...[
                    const SizedBox(height: 14),
                    Text(tr('On réveille le commissaire, ça peut prendre une minute.', 'Waking up the chief, this can take a minute.'), style: T.body(17, color: Pal.white, weight: 600), textAlign: TextAlign.center),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
