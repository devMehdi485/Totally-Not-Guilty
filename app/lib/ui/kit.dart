import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Ink;

import '../art/brand.dart';
import '../art/ink.dart';
import '../art/scenes.dart';
import '../art/suspects.dart';
import '../core/app.dart';
import '../core/audio.dart';
import 'clock.dart';
import 'icons.dart';

export '../art/ink.dart' show Pal, Mood, Pose;
export 'icons.dart';

// --- Texte ----------------------------------------------------------------------------

abstract final class T {
  static TextStyle shout(double size, {Color color = Pal.ink, double height = 1.02}) =>
      TextStyle(fontFamily: 'Bagel Fat One', fontSize: size, color: color, height: height, letterSpacing: .2);
  static TextStyle body(double size, {Color color = Pal.ink, int weight = 500, double height = 1.3}) => TextStyle(
    fontFamily: 'Gabarito',
    fontSize: size,
    color: color,
    height: height,
    fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
  );
  static TextStyle type(double size, {Color color = Pal.ink, bool bold = false, double height = 1.3}) =>
      TextStyle(fontFamily: 'Courier Prime', fontSize: size, color: color, height: height, fontWeight: bold ? FontWeight.w700 : FontWeight.w400);
}

/// Vrai quand l'écran est assez large pour la mise en page « plateau ».
bool isWide(BuildContext context) {
  final s = MediaQuery.sizeOf(context);
  return s.width >= 900 && s.width > s.height * 1.1;
}

// --- Boîtes et boutons -----------------------------------------------------------------

class _BoxPainter extends CustomPainter {
  _BoxPainter({required this.fill, required this.radius, required this.width, required this.lift, required this.seed, this.border = Pal.ink});
  final Color fill, border;
  final double radius, width, lift;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final k = Ink(canvas, t: seed / 7, w: width, wob: math.min(1.6, size.shortestSide / 40));
    final r = Rect.fromLTWH(width / 2, width / 2, size.width - width, size.height - width - lift);
    final rad = math.min(radius, r.shortestSide / 2);
    if (lift > 0) k.fill(k.box(r.shift(Offset(0, lift)).inflate(width / 2), rad), border);
    k.fill(k.box(r, rad), fill);
    if (width > 0) k.line(k.box(r, rad), color: border);
  }

  @override
  bool shouldRepaint(_BoxPainter o) => o.fill != fill || o.lift != lift || o.seed != seed || o.width != width || o.border != border || o.radius != radius;
}

/// Panneau à contour d'encre, façon autocollant découpé.
class InkBox extends StatelessWidget {
  const InkBox({super.key, required this.child, this.color = Pal.paper, this.border = Pal.ink, this.radius = 20, this.stroke = 3.5, this.lift = 5, this.padding = const EdgeInsets.all(16), this.seed = 1});
  final Widget child;
  final Color color, border;
  final double radius, stroke, lift;
  final EdgeInsets padding;
  final int seed;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _BoxPainter(fill: color, border: border, radius: radius, width: stroke, lift: lift, seed: seed),
    child: Padding(padding: padding + EdgeInsets.only(bottom: lift), child: child),
  );
}

/// Zone cliquable qui s'écrase sous le doigt, répond au survol et au clavier.
class Squish extends StatefulWidget {
  const Squish({super.key, required this.onTap, required this.builder, this.label, this.sound = 'tap', this.selected});
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool hover, double press) builder;
  final String? label, sound;
  final bool? selected;

  @override
  State<Squish> createState() => _SquishState();
}

class _SquishState extends State<Squish> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 70), reverseDuration: const Duration(milliseconds: 220));
  bool _hover = false, _focus = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap() {
    audio.unlock();
    if (widget.onTap == null) return;
    if (widget.sound != null) audio.play(widget.sound!, .7);
    app.buzz();
    widget.onTap!();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    selected: widget.selected,
    label: widget.label,
    onTap: widget.onTap == null ? null : _tap,
    child: FocusableActionDetector(
      enabled: widget.onTap != null,
      mouseCursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _hover = v),
      onShowFocusHighlight: (v) => setState(() => _focus = v),
      actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _tap())},
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: widget.onTap == null ? null : (_) => _c.forward(),
        onTapCancel: _c.reverse,
        onTapUp: (_) => _c.reverse(),
        onTap: widget.onTap == null ? null : _tap,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final p = _c.status == AnimationStatus.reverse ? Curves.easeInBack.transform(_c.value).clamp(-.4, 1.0) : _c.value;
            return DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: _focus ? Border.all(color: Pal.blue, width: 4, strokeAlign: BorderSide.strokeAlignOutside) : null,
              ),
              child: Transform.scale(scale: 1 - p * .035, child: widget.builder(context, _hover, p.toDouble())),
            );
          },
        ),
      ),
    ),
  );
}

enum BtnSize { small, normal, big }

class InkButton extends StatelessWidget {
  const InkButton(this.text, {super.key, required this.onTap, this.icon, this.color = Pal.mustard, this.fg = Pal.ink, this.size = BtnSize.normal, this.expand = false, this.busy = false, this.sound = 'tap'});
  final String text;
  final VoidCallback? onTap;
  final Glyph? icon;
  final Color color, fg;
  final BtnSize size;
  final bool expand, busy;
  final String? sound;

  @override
  Widget build(BuildContext context) {
    final (font, pad, lift, stroke) = switch (size) {
      BtnSize.small => (15.0, const EdgeInsets.symmetric(horizontal: 14, vertical: 10), 4.0, 3.0),
      BtnSize.normal => (19.0, const EdgeInsets.symmetric(horizontal: 20, vertical: 14), 5.0, 3.5),
      BtnSize.big => (27.0, const EdgeInsets.symmetric(horizontal: 30, vertical: 18), 8.0, 4.5),
    };
    final off = onTap == null || busy;
    return Squish(
      onTap: off ? null : onTap,
      sound: sound,
      builder: (context, hover, press) {
        final row = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy) ...[
              SizedBox(width: font * 1.9, height: font, child: const GooglyLoader()),
              if (text.isNotEmpty) SizedBox(width: font * .45),
            ] else if (icon != null) ...[
              InkIcon(icon!, size: font * 1.25, color: fg),
              if (text.isNotEmpty) SizedBox(width: font * .45),
            ],
            if (text.isNotEmpty) Flexible(child: Text(text, textAlign: TextAlign.center, style: T.shout(font, color: fg))),
          ],
        );
        return Opacity(
          opacity: off && !busy ? .45 : 1,
          child: Transform.translate(
            offset: Offset(0, press * lift * .8 - (hover && press == 0 ? 2 : 0)),
            child: InkBox(
              color: hover ? Color.lerp(color, Pal.white, .22)! : color,
              radius: 18,
              stroke: stroke,
              lift: math.max(0, lift * (1 - press * .8)).toDouble(),
              padding: pad + EdgeInsets.only(bottom: math.min(lift, lift * press * .8).toDouble()),
              seed: text.length % 5,
              child: row,
            ),
          ),
        );
      },
    );
  }
}

class RoundButton extends StatelessWidget {
  const RoundButton(this.icon, {super.key, required this.onTap, required this.label, this.color = Pal.paper, this.fg = Pal.ink, this.size = 48, this.badge, this.sound = 'tap'});
  final Glyph icon;
  final VoidCallback? onTap;
  final String label;
  final Color color, fg;
  final double size;
  final int? badge;
  final String? sound;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Squish(
      label: label,
      onTap: onTap,
      sound: sound,
      builder: (context, hover, press) => Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              width: size,
              height: size + 4,
              child: InkBox(
                color: hover ? Color.lerp(color, Pal.white, .25)! : color,
                radius: size * .36,
                stroke: 3,
                lift: 4 * (1 - press),
                padding: EdgeInsets.zero,
                child: Center(child: InkIcon(icon, size: size * .52, color: fg)),
              ),
            ),
            if ((badge ?? 0) > 0)
              Positioned(
                right: -5,
                top: -6,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Pal.tomato, border: Border.all(width: 2.5), borderRadius: BorderRadius.circular(20)),
                  child: Text('$badge', style: T.body(12, color: Pal.white, weight: 800, height: 1.1)),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Petite étiquette.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = Pal.ink, this.fg = Pal.paper, this.icon, this.size = 13});
  final String text;
  final Color color, fg;
  final Glyph? icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: size * .75, vertical: size * .36),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size * .75)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[InkIcon(icon!, size: size * 1.15, color: fg), SizedBox(width: size * .4)],
        Flexible(child: Text(text, style: T.body(size, color: fg, weight: 700, height: 1.15))),
      ],
    ),
  );
}

// --- Dessins vivants --------------------------------------------------------------------

class _Live extends CustomPainter {
  _Live(this.draw, this.beat) : super(repaint: beat);
  final void Function(Canvas canvas, Size size) draw;
  final Listenable? beat;
  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);
  @override
  bool shouldRepaint(_Live old) => true;
}

/// Position de la souris, partagée : tous les yeux du jeu la suivent.
final pointer = ValueNotifier<Offset?>(null);

class LogoView extends StatelessWidget {
  const LogoView({super.key, required this.width});
  final double width;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Totally Not Guilty',
    image: true,
    child: SizedBox(
      width: width,
      height: width / logoRatio,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _Live((c, s) {
            final t = Clock.now;
            // Ils regardent à gauche, à droite… jamais en face.
            final x = math.sin(t * .9) > 0 ? .9 : -.9;
            paintLogo(c, Offset.zero & s, t, look: Offset(x, math.sin(t * 1.7) * .25));
          }, Clock.boil),
        ),
      ),
    ),
  );
}

class SuspectView extends StatefulWidget {
  const SuspectView(this.id, {super.key, this.mood = Mood.calm, this.stress = 0, this.cracked = false, this.look, this.mouth, this.live = true});
  final String id;
  final Mood mood;
  final double stress;
  final bool cracked;
  final Offset? look;
  final double Function()? mouth;

  /// Vrai : animation fluide. Faux : simple trait qui tremble.
  final bool live;

  @override
  State<SuspectView> createState() => _SuspectViewState();
}

class _SuspectViewState extends State<SuspectView> {
  double _talk = 0, _stress = 0;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _Live((c, s) {
        final calm = app.calm;
        _talk += ((widget.mouth?.call() ?? 0) - _talk) * .45;
        _stress += (widget.stress - _stress) * .08;
        if (!widget.live) _stress = widget.stress;
        var look = widget.look;
        final p = pointer.value;
        if (look == null && p != null) {
          final box = context.findRenderObject() as RenderBox?;
          if (box != null && box.attached) {
            final d = box.globalToLocal(p) - Offset(s.width / 2, s.height * .38);
            final len = math.max(d.distance, 1.0);
            look = d / len * math.min(1.0, len / 180);
          }
        }
        paintSuspect(
          c,
          Offset.zero & s,
          widget.id,
          Pose(
            t: calm ? (Clock.now * 2).floor() / 2 : Clock.now + widget.id.length * 1.7,
            talk: _talk,
            stress: calm ? math.min(_stress, .5) : _stress,
            mood: widget.mood,
            look: look ?? Offset(math.sin(Clock.now * .7 + widget.id.length) * .5, 0),
            cracked: widget.cracked && !calm,
          ),
          still: calm,
        );
      }, widget.live ? Clock.fast : Clock.boil),
      child: const SizedBox.expand(),
    ),
  );
}

class SceneView extends StatelessWidget {
  const SceneView(this.id, {super.key, this.live = true});
  final String id;
  final bool live;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _Live((c, s) {
        var look = Offset(math.sin(Clock.now * .6) * .6, .1);
        final p = pointer.value;
        final box = context.findRenderObject() as RenderBox?;
        if (p != null && box != null && box.attached) {
          final d = box.globalToLocal(p) - s.center(Offset.zero);
          look = Offset((d.dx / s.width * 2).clamp(-1, 1), (d.dy / s.height * 2).clamp(-1, 1));
        }
        paintScene(c, Offset.zero & s, id, live ? Clock.now : 1.3, look: look, still: app.calm);
      }, live ? Clock.boil : null),
      child: const SizedBox.expand(),
    ),
  );
}

/// Fond « mur de tapissage ».
class LineupWall extends StatelessWidget {
  const LineupWall({super.key, this.color = Pal.blue, this.child, this.step = 72, this.numbers = true});
  final Color color;
  final Widget? child;
  final double step;
  final bool numbers;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _WallPainter(color, step, numbers),
    child: child ?? const SizedBox.expand(),
  );
}

class _WallPainter extends CustomPainter {
  _WallPainter(this.color, this.step, this.numbers);
  final Color color;
  final double step;
  final bool numbers;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    paintHeightChart(canvas, size, line: Color.lerp(color, Pal.white, .2)!, step: step, numbers: numbers, top: step * .4);
  }

  @override
  bool shouldRepaint(_WallPainter o) => o.color != color || o.step != step;
}

/// Chargement : deux yeux qui cherchent.
class GooglyLoader extends StatelessWidget {
  const GooglyLoader({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Live((c, s) {
      final r = math.min(s.height * .46, s.width * .22);
      final a = Clock.now * 5;
      final k = Ink(c, t: Clock.now, w: r * .2, wob: r * .03);
      final p = Pose(t: 1.31, look: Offset(math.cos(a), math.sin(a)), mood: Mood.happy);
      k.eye(Offset(s.width / 2 - r * 1.05, s.height / 2), r, p);
      k.eye(Offset(s.width / 2 + r * 1.05, s.height / 2), r, p);
    }, Clock.fast),
    child: const SizedBox.expand(),
  );
}

class StampView extends StatelessWidget {
  const StampView(this.text, {super.key, required this.width, this.color = Pal.tomato, this.angle = -.12});
  final String text;
  final double width, angle;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n').length;
    final h = width * (96 + lines * 128 + 40) / 600 + width * .12;
    return Semantics(
      label: text.replaceAll('\n', ' '),
      child: CustomPaint(size: Size(width * 1.06, h), painter: _Live((c, s) => paintStamp(c, text, s.center(Offset.zero), width, color: color, angle: angle), null)),
    );
  }
}

/// Titre en grosses lettres découpées.
class InkTitle extends StatelessWidget {
  const InkTitle(this.text, {super.key, this.size = 44, this.color = Pal.paper, this.align = Alignment.center, this.live = false});
  final String text;
  final double size;
  final Color color;
  final Alignment align;
  final bool live;
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: text,
    child: LayoutBuilder(
      builder: (context, box) {
        final lines = _wrap(text, box.maxWidth.isFinite ? box.maxWidth : 2000);
        return CustomPaint(
          size: Size(box.maxWidth.isFinite ? box.maxWidth : _measure(text) + size * .3, lines.length * size * .98 + size * .26),
          painter: _Live((c, s) {
            for (var i = 0; i < lines.length; i++) {
              final w = math.min(_measure(lines[i]) + size * .24, s.width);
              final x = align.x < 0 ? w / 2 : align.x > 0 ? s.width - w / 2 : s.width / 2;
              paintInkText(c, lines[i], Offset(x, size * .56 + i * size * .98), size: size, t: live ? Clock.now : 1, fill: color, maxWidth: s.width - size * .24, wobble: .7);
            }
          }, live ? Clock.boil : null),
        );
      },
    ),
  );

  double _measure(String s) {
    final tp = TextPainter(text: TextSpan(text: s, style: TextStyle(fontFamily: 'Bagel Fat One', fontSize: size, height: 1)), textDirection: TextDirection.ltr)..layout();
    final w = tp.width;
    tp.dispose();
    return w;
  }

  List<String> _wrap(String s, double max) {
    final out = <String>[];
    var line = '';
    // Un « ! » ou un « ? » ne passe jamais seul à la ligne.
    for (final word in s.replaceAllMapped(RegExp(r' ([!?:»])'), (m) => '\u00A0${m[1]}').split(' ')) {
      final next = line.isEmpty ? word : '$line $word';
      if (line.isNotEmpty && _measure(next) + size * .3 > max) {
        out.add(line);
        line = word;
      } else {
        line = next;
      }
    }
    return out..add(line);
  }
}

// --- Divers -------------------------------------------------------------------------------

/// Apparition en rebond, avec décalage.
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child, this.delay = 0, this.from = const Offset(0, 26), this.curve = Curves.easeOutBack});
  final Widget child;
  final int delay;
  final Offset from;
  final Curve curve;
  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: Duration(milliseconds: 420 + widget.delay));
  @override
  void initState() {
    super.initState();
    _c.forward(from: app.calm ? 1 : 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (context, child) {
      final start = widget.delay / (420 + widget.delay);
      final v = ((_c.value - start) / (1 - start)).clamp(0.0, 1.0);
      final e = widget.curve.transform(v);
      return Opacity(opacity: Curves.easeOut.transform(v), child: Transform.translate(offset: widget.from * (1 - e), child: Transform.scale(scale: .92 + .08 * e, child: child)));
    },
  );
}

/// Transition « iris » de dessin animé : la nouvelle page s'ouvre dans un cercle.
Route<R> irisRoute<R>(Widget page, {String? name}) => PageRouteBuilder<R>(
  settings: RouteSettings(name: name),
  transitionDuration: const Duration(milliseconds: 520),
  reverseTransitionDuration: const Duration(milliseconds: 260),
  pageBuilder: (_, _, _) => page,
  transitionsBuilder: (context, a, _, child) {
    if (app.calm) return FadeTransition(opacity: a, child: child);
    if (a.status == AnimationStatus.reverse) return FadeTransition(opacity: a, child: child);
    return AnimatedBuilder(
      animation: a,
      child: child,
      builder: (context, child) {
        final v = Curves.easeInOutCubic.transform(a.value);
        return CustomPaint(
          foregroundPainter: v < 1 ? _IrisRing(v) : null,
          child: ClipPath(clipper: _Iris(v), child: child),
        );
      },
    );
  },
);

double _irisRadius(Size s, double v) => s.bottomRight(Offset.zero).distance / 2 * v * 1.05;

class _Iris extends CustomClipper<Path> {
  _Iris(this.v);
  final double v;
  @override
  Path getClip(Size s) => v >= 1 ? (Path()..addRect(Offset.zero & s)) : (Path()..addOval(Rect.fromCircle(center: s.center(Offset.zero), radius: _irisRadius(s, v))));
  @override
  bool shouldReclip(_Iris o) => o.v != v;
}

class _IrisRing extends CustomPainter {
  _IrisRing(this.v);
  final double v;
  @override
  void paint(Canvas canvas, Size s) => canvas.drawCircle(
    s.center(Offset.zero),
    _irisRadius(s, v),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14,
  );
  @override
  bool shouldRepaint(_IrisRing o) => o.v != v;
}

/// Champ de texte à contour d'encre.
class InkField extends StatelessWidget {
  const InkField({super.key, required this.controller, required this.hint, this.focus, this.onSubmit, this.password = false, this.email = false, this.maxLength, this.trailing, this.autofocus = false, this.autofill});
  final TextEditingController controller;
  final String hint;
  final FocusNode? focus;
  final ValueChanged<String>? onSubmit;
  final bool password, email, autofocus;
  final int? maxLength;
  final Widget? trailing;
  final Iterable<String>? autofill;

  @override
  Widget build(BuildContext context) => InkBox(
    color: Pal.white,
    radius: 16,
    lift: 0,
    padding: EdgeInsets.fromLTRB(16, 4, trailing == null ? 16 : 6, 4),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focus,
            autofocus: autofocus,
            obscureText: password,
            keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
            autofillHints: autofill,
            autocorrect: !password && !email,
            textInputAction: TextInputAction.send,
            onSubmitted: onSubmit,
            style: T.body(18),
            cursorColor: Pal.tomato,
            cursorWidth: 3,
            inputFormatters: [if (maxLength != null) LengthLimitingTextInputFormatter(maxLength)],
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: T.body(18, color: Pal.ink.withValues(alpha: .55)),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Message bref en bas d'écran.
void toast(BuildContext context, String text, {Color color = Pal.ink, Color fg = Pal.paper}) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        behavior: SnackBarBehavior.floating,
        duration: Duration(milliseconds: 1800 + text.length * 40),
        content: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: InkBox(color: color, border: fg, lift: 0, stroke: 3, child: Text(text, textAlign: TextAlign.center, style: T.body(16, color: fg, weight: 600))),
          ),
        ),
      ),
    );
}

/// Feuille modale : en bas sur téléphone, centrée sur grand écran.
Future<R?> showSheet<R>(BuildContext context, WidgetBuilder builder, {double maxWidth = 560, Color color = Pal.paper}) => showGeneralDialog<R>(
  context: context,
  barrierDismissible: true,
  barrierLabel: tr('Fermer', 'Close'),
  barrierColor: Pal.ink.withValues(alpha: .72),
  transitionDuration: const Duration(milliseconds: 300),
  transitionBuilder: (context, a, _, child) {
    final v = Curves.easeOutBack.transform(a.value);
    return Opacity(opacity: a.value, child: Transform.translate(offset: Offset(0, (1 - v) * 90), child: child));
  },
  pageBuilder: (context, _, _) {
    final wide = isWide(context);
    return SafeArea(
      child: Align(
        alignment: wide ? Alignment.center : Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 24, 12, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Material(
              type: MaterialType.transparency,
              child: InkBox(
                color: color,
                radius: 28,
                stroke: 5,
                lift: 8,
                padding: EdgeInsets.zero,
                child: SingleChildScrollView(padding: const EdgeInsets.all(22), child: Builder(builder: builder)),
              ),
            ),
          ),
        ),
      ),
    );
  },
);

/// Page standard : fond, zone sûre, bouton retour, largeur de lecture confortable.
class GamePage extends StatelessWidget {
  const GamePage({super.key, required this.title, required this.child, this.color = Pal.blue, this.actions = const [], this.maxWidth = 1180, this.onBack});
  final String title;
  final Widget child;
  final Color color;
  final List<Widget> actions;
  final double maxWidth;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return Scaffold(
      backgroundColor: color,
      body: LineupWall(
        color: color,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(wide ? 28 : 14, 14, wide ? 28 : 14, 8),
                child: Row(
                  children: [
                    RoundButton(Glyph.back, label: tr('Retour', 'Back'), onTap: onBack ?? () => Navigator.maybePop(context)),
                    const SizedBox(width: 14),
                    Expanded(child: InkTitle(title, size: wide ? 46 : 31, align: Alignment.centerLeft)),
                    ...actions,
                  ],
                ),
              ),
              Expanded(child: Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sur grand écran, tout grandit ensemble : en plein écran ou en stream, rien ne reste minuscule.
class BigScreen extends StatelessWidget {
  const BigScreen({super.key, required this.child});
  final Widget child;

  static double scaleFor(Size s) => s.width < 1000 || s.height < 560 ? 1 : math.min(s.width / 1440, s.height / 810).clamp(1, 2.4).toDouble();

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final k = scaleFor(mq.size);
    if (k == 1) return child;
    final size = mq.size / k;
    return FittedBox(
      child: SizedBox.fromSize(
        size: size,
        child: MediaQuery(
          data: mq.copyWith(size: size, devicePixelRatio: mq.devicePixelRatio * k, padding: mq.padding / k, viewPadding: mq.viewPadding / k, viewInsets: mq.viewInsets / k),
          child: child,
        ),
      ),
    );
  }
}
