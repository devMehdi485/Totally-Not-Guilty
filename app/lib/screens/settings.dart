import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Ink;
import 'package:url_launcher/url_launcher.dart';

import '../core/api.dart';
import '../core/app.dart';
import '../core/audio.dart';
import '../core/chat.dart';
import '../core/voice.dart';
import '../ui/kit.dart';
import 'onboarding.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.section});
  final String? section;
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _twitch = TextEditingController(text: app.twitch)
    ..addListener(() {
      final v = TwitchChat.clean(_twitch.text);
      if (v != app.twitch) app.update(() => app.twitch = v);
    });

  @override
  void dispose() {
    _twitch.dispose();
    super.dispose();
  }

  void _web(String path) => launchUrl(Uri.parse('$apiBase$path'), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: app,
    builder: (context, _) {
      final wide = isWide(context);
      final account = _Section(Glyph.person, tr('Mon dossier', 'My file'), [const _AccountBox()]);
      final sound = _Section(Glyph.volume, tr('Son et voix', 'Sound and voice'), [
        _Slider(tr('Musique', 'Music'), app.music, (v) => app.update(() => app.music = v)),
        _Slider(tr('Bruitages', 'Sound effects'), app.sfx, (v) => app.update(() => app.sfx = v), onEnd: () => audio.play('pop')),
        _Choice<VoiceMode>(tr('Voix des suspects', 'Suspect voices'), app.voice, {
          VoiceMode.speech: tr('Voix', 'Speech'),
          VoiceMode.babble: tr('Charabia', 'Gibberish'),
          VoiceMode.off: tr('Muet', 'Mute'),
        }, (v) {
          app.update(() => app.voice = v);
          final s = app.catalog!.caseOf('cereal').suspect('mamie');
          unawaited(voice.say(s, tr('Moi ? Je suis totalement pas coupable, mon petit.', 'Me? Totally not guilty, sweetie.')));
        }),
      ]);
      final comfort = _Section(Glyph.heart, tr('Confort', 'Comfort'), [
        _Choice<String>(tr('Langue', 'Language'), app.lang, const {'fr': 'Français', 'en': 'English'}, (v) => unawaited(app.setLang(v))),
        if (!kIsWeb) _Toggle(tr('Vibrations', 'Vibration'), app.haptics, (v) => app.update(() => app.haptics = v)),
        _Toggle(tr('Gros sous-titres', 'Large subtitles'), app.bigText, (v) => app.update(() => app.bigText = v)),
        _Toggle(tr('Mode calme : moins d’animations et de secousses', 'Calm mode: fewer animations and shakes'), app.calm, (v) => app.update(() => app.calm = v)),
        const SizedBox(height: 4),
        InkButton(tr('Revoir l’entraînement', 'Replay the training'), size: BtnSize.small, icon: Glyph.play, color: Pal.white, onTap: () => Navigator.of(context).push(irisRoute(const OnboardingScreen(again: true)))),
      ]);
      final stream = _Section(Glyph.people, tr('Mode streamer', 'Streamer mode'), [
        _Toggle(tr('Activer', 'Turn on'), app.streamer, (v) => app.update(() => app.streamer = v)),
        Text(
          tr('Sous-titres géants, place pour ta webcam, e-mail et prix cachés, vote du public. La mise en page large s’affiche sur PC.', 'Giant subtitles, a webcam slot, hidden email and prices, audience votes. The wide layout shows up on PC.'),
          style: T.body(15),
        ),
        const SizedBox(height: 10),
        InkField(controller: _twitch, hint: tr('Ta chaîne Twitch (facultatif)', 'Your Twitch channel (optional)'), maxLength: 60),
        const SizedBox(height: 6),
        Text(tr('Le chat votera avec !1, !2, !3. Rien à autoriser : on lit seulement les votes.', 'Chat votes with !1, !2, !3. Nothing to authorize: we only read votes.'), style: T.body(14)),
      ]);
      final legal = _Section(Glyph.book, tr('Papiers', 'Paperwork'), [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            InkButton(tr('Confidentialité', 'Privacy'), size: BtnSize.small, color: Pal.white, onTap: () => _web('/privacy?lang=${app.lang}')),
            InkButton(tr('Conditions', 'Terms'), size: BtnSize.small, color: Pal.white, onTap: () => _web('/terms?lang=${app.lang}')),
            InkButton(tr('Licences', 'Licences'), size: BtnSize.small, color: Pal.white, onTap: () => showLicensePage(context: context, applicationName: 'Totally Not Guilty')),
          ],
        ),
        const SizedBox(height: 10),
        Text(tr('Les suspects improvisent grâce à une IA. Tu peux signaler une réplique avec le drapeau pendant l’interrogatoire.', 'Suspects improvise with AI. You can report any line with the flag during an interrogation.'), style: T.body(14.5)),
      ]);
      return GamePage(
        title: tr('Réglages', 'Settings'),
        color: const Color(0xFF2BA98C),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Column(children: [account, stream])),
                    const SizedBox(width: 18),
                    Expanded(child: Column(children: [sound, comfort, legal])),
                  ],
                )
              : Column(children: [if (widget.section == 'account') account, sound, comfort, stream, if (widget.section != 'account') account, legal]),
        ),
      );
    },
  );
}

class _Section extends StatelessWidget {
  const _Section(this.icon, this.title, this.children);
  final Glyph icon;
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: InkBox(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [InkIcon(icon, size: 24), const SizedBox(width: 10), Expanded(child: Text(title, style: T.shout(23)))]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    ),
  );
}

/// Curseur maison : celui de Flutter pose un calque plein écran qui gêne les lecteurs d'écran sur le web.
class _Slider extends StatelessWidget {
  const _Slider(this.label, this.value, this.onChanged, {this.onEnd});
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final VoidCallback? onEnd;

  void _step(double d) {
    onChanged((value + d).clamp(0, 1).toDouble());
    onEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    String pct(double v) => '${(v.clamp(0, 1) * 100).round()} %';
    return Row(
      children: [
        SizedBox(width: 104, child: ExcludeSemantics(child: Text(label, style: T.body(16.5, weight: 600)))),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              const knob = 26.0;
              void at(Offset p) => onChanged(((p.dx - knob / 2) / (box.maxWidth - knob)).clamp(0, 1).toDouble());
              return Semantics(
                slider: true,
                label: label,
                value: pct(value),
                increasedValue: pct(value + .1),
                decreasedValue: pct(value - .1),
                onIncrease: () => _step(.1),
                onDecrease: () => _step(-.1),
                child: FocusableActionDetector(
                  mouseCursor: SystemMouseCursors.click,
                  shortcuts: const {
                    SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(.1),
                    SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(-.1),
                  },
                  actions: {_StepIntent: CallbackAction<_StepIntent>(onInvoke: (i) => _step(i.by))},
                  child: Builder(
                    builder: (context) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTapDown: (d) => at(d.localPosition),
                      onTapUp: (_) => onEnd?.call(),
                      onHorizontalDragUpdate: (d) => at(d.localPosition),
                      onHorizontalDragEnd: (_) => onEnd?.call(),
                      child: SizedBox(
                        height: 48,
                        child: CustomPaint(size: Size.infinite, painter: _SliderPainter(value, Focus.of(context).hasFocus)),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StepIntent extends Intent {
  const _StepIntent(this.by);
  final double by;
}

class _SliderPainter extends CustomPainter {
  const _SliderPainter(this.v, this.focused);
  final double v;
  final bool focused;
  @override
  void paint(Canvas canvas, Size s) {
    const r = 13.0;
    final y = s.height / 2, x = r + (s.width - 2 * r) * v;
    final line = Paint()
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(r, y), Offset(s.width - r, y), line..color = const Color(0xFFD9CDB2))
      ..drawLine(Offset(r, y), Offset(x, y), line..color = Pal.tomato)
      ..drawCircle(Offset(x, y), r, Paint()..color = Pal.ink);
    // Une pupille, évidemment.
    canvas.drawCircle(Offset(x + 3, y - 3), 4, Paint()..color = Pal.white);
    if (focused) {
      canvas.drawCircle(
        Offset(x, y),
        r + 5,
        Paint()
          ..color = Pal.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  @override
  bool shouldRepaint(_SliderPainter o) => o.v != v || o.focused != focused;
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.label, this.value, this.onChanged);
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      toggled: value,
      child: Squish(
        onTap: () => onChanged(!value),
        builder: (context, hover, press) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(child: Text(label, style: T.body(16.5, weight: 600))),
              const SizedBox(width: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 58,
                height: 34,
                padding: const EdgeInsets.all(3),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value ? Pal.mint : const Color(0xFFD9CDB2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(width: 3),
                ),
                child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: Pal.ink, shape: BoxShape.circle)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Choice<V> extends StatelessWidget {
  const _Choice(this.label, this.value, this.options, this.onChanged);
  final String label;
  final V value;
  final Map<V, String> options;
  final ValueChanged<V> onChanged;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: T.body(16.5, weight: 600)),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (i, e) in options.entries.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: Squish(
                  onTap: () => onChanged(e.key),
                  selected: e.key == value,
                  builder: (context, hover, press) => Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                    decoration: BoxDecoration(
                      color: e.key == value ? Pal.mustard : Pal.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(width: 3),
                    ),
                    child: Text(e.value, style: T.body(15.5, weight: 700), textAlign: TextAlign.center),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    ),
  );
}

class _AccountBox extends StatelessWidget {
  const _AccountBox();
  // Écoute l'état elle-même : un widget const n'est pas redessiné avec son parent.
  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: app, builder: (context, _) => _box(context));

  Widget _box(BuildContext context) {
    final me = app.me!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Tag(tr('Niveau ${me.level}', 'Level ${me.level}'), icon: Glyph.star, size: 14),
            Tag(tr('${me.wins} résolues sur ${me.games}', '${me.wins} solved of ${me.games}'), icon: Glyph.trophy, size: 14),
            Tag(tr('${me.mythos} mensonges cassés', '${me.mythos} lies busted'), icon: Glyph.bolt, size: 14),
            if (me.streak > 0) Tag(tr('${me.streak} jours de suite', '${me.streak}-day streak'), icon: Glyph.flame, size: 14),
          ],
        ),
        const SizedBox(height: 14),
        if (me.email == null) ...[
          Text(tr('Tu joues en invité. Avec un compte, ta progression et tes achats te suivent sur le web et sur Android.', 'You’re playing as a guest. With an account, your progress and purchases follow you on web and Android.'), style: T.body(15.5)),
          const SizedBox(height: 12),
          InkButton(tr('Créer un compte', 'Create an account'), icon: Glyph.person, onTap: () => showSheet<bool>(context, (context) => const AccountForm())),
          const SizedBox(height: 10),
          InkButton(tr('J’ai déjà un compte', 'I have an account'), size: BtnSize.small, color: Pal.white, onTap: () => showSheet<bool>(context, (context) => const AccountForm(login: true))),
        ] else ...[
          Row(
            children: [
              InkIcon(app.streamer ? Glyph.eyeOff : Glyph.mail, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(app.streamer ? tr('E-mail caché (mode streamer)', 'Email hidden (streamer mode)') : me.email!, style: T.body(16, weight: 700))),
            ],
          ),
          const SizedBox(height: 12),
          InkButton(tr('Se déconnecter', 'Log out'), size: BtnSize.small, color: Pal.white, onTap: () => unawaited(app.logout())),
        ],
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: () => _delete(context),
            child: Text(tr('Supprimer mes données', 'Delete my data'), style: T.body(15, color: const Color(0xFFB3200F), weight: 700)),
          ),
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context) async {
    final yes = await showSheet<bool>(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr('Tout effacer ?', 'Erase everything?'), style: T.shout(26)),
          const SizedBox(height: 10),
          Text(tr('Progression, compte et achats liés disparaissent pour toujours. Même nous, on ne pourra pas les retrouver.', 'Progress, account and linked purchases are gone forever. Even we can’t bring them back.'), style: T.body(16), textAlign: TextAlign.center),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              InkButton(tr('Je garde tout', 'Keep it all'), onTap: () => Navigator.pop(context, false)),
              InkButton(tr('Tout effacer', 'Erase it all'), color: Pal.tomato, onTap: () => Navigator.pop(context, true)),
            ],
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await app.deleteAccount();
      if (context.mounted) toast(context, tr('C’est effacé. On ne s’est jamais vus.', 'Erased. We never met.'));
    } catch (e) {
      if (context.mounted) toast(context, errorText(e));
    }
  }
}

/// Création de compte, connexion et mot de passe oublié. Rend vrai si on ressort connecté.
class AccountForm extends StatefulWidget {
  const AccountForm({super.key, this.login = false, this.reason});
  final bool login;
  final String? reason;
  @override
  State<AccountForm> createState() => _AccountFormState();
}

enum _Mode { create, login, forgot, code }

class _AccountFormState extends State<AccountForm> {
  late _Mode _mode = widget.login ? _Mode.login : _Mode.create;
  final _email = TextEditingController(), _pass = TextEditingController(), _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final mail = _email.text.trim();
    try {
      switch (_mode) {
        case _Mode.create:
          await app.register(mail, _pass.text);
        case _Mode.login:
          await app.login(mail, _pass.text);
        case _Mode.forgot:
          await app.askReset(mail);
          setState(() {
            _busy = false;
            _pass.clear();
            _mode = _Mode.code;
          });
          return;
        case _Mode.code:
          await app.confirmReset(mail, _code.text.trim(), _pass.text);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorText(e);
        });
      }
    }
  }

  void _to(_Mode m) => setState(() {
    _mode = m;
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    final (title, action) = switch (_mode) {
      _Mode.create => (tr('Ouvrir un dossier', 'Open a file'), tr('Créer mon compte', 'Create my account')),
      _Mode.login => (tr('Te revoilà !', 'You’re back!'), tr('Me connecter', 'Log in')),
      _Mode.forgot => (tr('Mot de passe évaporé', 'Password evaporated'), tr('Recevoir un code', 'Send me a code')),
      _Mode.code => (tr('Regarde tes e-mails', 'Check your email'), tr('Changer mon mot de passe', 'Change my password')),
    };
    Widget link(String text, _Mode m) => TextButton(onPressed: _busy ? null : () => _to(m), child: Text(text, style: T.body(15.5, color: Pal.blue, weight: 700)));
    return AutofillGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: T.shout(27), textAlign: TextAlign.center),
          if (widget.reason != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(widget.reason!, style: T.body(16), textAlign: TextAlign.center)),
          const SizedBox(height: 16),
          if (_mode != _Mode.code) InkField(controller: _email, hint: tr('E-mail', 'Email'), email: true, autofill: const [AutofillHints.email]),
          if (_mode == _Mode.code) InkField(controller: _code, hint: tr('Code reçu par e-mail', 'Code from the email'), maxLength: 12),
          if (_mode != _Mode.forgot) ...[
            const SizedBox(height: 10),
            InkField(controller: _pass, hint: _mode == _Mode.login ? tr('Mot de passe', 'Password') : tr('Mot de passe (8 caractères minimum)', 'Password (8+ characters)'), password: true, autofill: [_mode == _Mode.login ? AutofillHints.password : AutofillHints.newPassword], onSubmit: (_) => _go()),
          ],
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_error!, style: T.body(16, color: const Color(0xFFB3200F), weight: 700), textAlign: TextAlign.center)),
          const SizedBox(height: 16),
          InkButton(action, expand: true, busy: _busy, onTap: _go),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              if (_mode != _Mode.login) link(tr('J’ai déjà un compte', 'I have an account'), _Mode.login),
              if (_mode == _Mode.login) link(tr('Créer un compte', 'Create an account'), _Mode.create),
              if (_mode == _Mode.login) link(tr('Mot de passe oublié', 'Forgot password'), _Mode.forgot),
            ],
          ),
        ],
      ),
    );
  }
}
