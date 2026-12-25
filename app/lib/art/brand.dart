import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'ink.dart';

/// Lignes de taille des photos d'identité judiciaire : le motif de fond du jeu.
void paintHeightChart(Canvas canvas, Size size, {required Color line, double step = 64, bool numbers = true, double top = 0}) {
  final thin = Paint()
    ..color = line
    ..strokeWidth = 3;
  final small = Paint()
    ..color = line
    ..strokeWidth = 2;
  var n = 0;
  for (var y = top; y < size.height + step; y += step) {
    canvas.drawLine(Offset(0, y), Offset(size.width, y), thin);
    for (var i = 1; i < 4; i++) {
      final yy = y + step * i / 4;
      canvas.drawLine(Offset(0, yy), Offset(i == 2 ? 26 : 14, yy), small);
      canvas.drawLine(Offset(size.width, yy), Offset(size.width - (i == 2 ? 26 : 14), yy), small);
    }
    if (numbers) {
      final tp = TextPainter(
        text: TextSpan(text: '${220 - n * 20}', style: TextStyle(fontFamily: 'Courier Prime', fontWeight: FontWeight.w700, fontSize: step * .28, color: line)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(34, y + 4));
      tp.paint(canvas, Offset(size.width - 34 - tp.width, y + 4));
      tp.dispose();
    }
    n++;
  }
}

/// Texte de titre avec contour d'encre, dessiné lettre par lettre.
void paintInkText(
  Canvas canvas,
  String text,
  Offset center, {
  required double size,
  required double t,
  Color fill = Pal.paper,
  Color ink = Pal.ink,
  double wobble = 1,
  double spacing = 0,
  double outline = .2,
  double? maxWidth,
  bool eyes = false,
  Offset look = Offset.zero,
  Offset shadow = const Offset(0, .07),
  Pose? pose,
}) {
  final glyphs = <(String, TextPainter, TextPainter)>[];
  var width = 0.0;
  for (final ch in text.split('')) {
    TextPainter make(Paint? stroke) => TextPainter(
      text: TextSpan(
        text: ch,
        style: TextStyle(fontFamily: 'Bagel Fat One', fontSize: size, height: 1, color: stroke == null ? fill : null, foreground: stroke),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final front = make(null);
    final back = make(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = size * outline
        ..color = ink,
    );
    glyphs.add((ch, front, back));
    width += front.width + spacing * size;
  }
  width -= spacing * size;
  final boil = (t * 7).floor() % 5;
  canvas.save();
  canvas.translate(center.dx, center.dy);
  if (maxWidth != null && width > maxWidth) canvas.scale(maxWidth / width);
  // Le contour passe d'abord partout, pour que les lettres ne se mordent pas entre elles.
  for (final pass in [0, 1]) {
    var x = -width / 2;
    for (var i = 0; i < glyphs.length; i++) {
      final (ch, front, back) = glyphs[i];
      final a = (noise(i, boil * wobble) - .5) * .05 * wobble + (noise(i, 77) - .5) * .09 * wobble;
      canvas.save();
      canvas.translate(x + front.width / 2, (noise(i, 31) - .5) * size * .07 * wobble);
      canvas.rotate(a);
      if (pass == 0) {
        back.paint(canvas, Offset(-front.width / 2, -front.height / 2));
        canvas.translate(shadow.dx * size, shadow.dy * size);
        back.paint(canvas, Offset(-front.width / 2, -front.height / 2));
      } else if (!(eyes && ch == 'O')) {
        front.paint(canvas, Offset(-front.width / 2, -front.height / 2));
      }
      if (pass == 1 && eyes && ch == 'O') {
        final k = Ink(canvas, t: t, w: size * .085, wob: size * .006);
        k.eye(Offset(0, size * .02), size * .35, pose ?? Pose(t: t, look: look, mood: Mood.happy), phase: i.toDouble(), blinkSeed: 9);
      }
      canvas.restore();
      x += front.width + spacing * size;
    }
  }
  canvas.restore();
  for (final (_, a, b) in glyphs) {
    a.dispose();
    b.dispose();
  }
}

/// Rapport largeur/hauteur du logo.
const logoRatio = 1.72;

/// Logo : les deux O regardent ailleurs, « GUILTY » est tamponné de travers.
void paintLogo(Canvas canvas, Rect rect, double t, {Offset look = Offset.zero}) {
  final w = math.min(rect.width, rect.height * logoRatio);
  canvas.save();
  canvas.translate(rect.center.dx, rect.center.dy);
  canvas.scale(w / 1000);
  paintInkText(canvas, 'TOTALLY', const Offset(0, -182), size: 236, t: t, fill: Pal.paper, eyes: true, look: look, maxWidth: 950);
  paintInkText(canvas, 'NOT', const Offset(-238, 42), size: 216, t: t + 3, fill: Pal.mustard, eyes: true, look: look, maxWidth: 440);
  canvas.save();
  canvas.translate(192, 128);
  canvas.rotate(-.085);
  final k = Ink(canvas, t: t, w: 15, wob: 3);
  final plate = Rect.fromCenter(center: Offset.zero, width: 590, height: 232);
  k.fill(k.box(plate.shift(const Offset(0, 16)), 34), Pal.ink);
  k.fill(k.box(plate, 34), Pal.tomato);
  k.line(k.box(plate, 34));
  k.line(k.box(plate.deflate(20), 20), color: Pal.paper, width: 8);
  paintInkText(canvas, 'GUILTY', const Offset(0, 2), size: 176, t: t + 5, fill: Pal.paper, outline: .12, wobble: .6, maxWidth: 500);
  canvas.restore();
  canvas.restore();
}

/// Icône de l'app : deux yeux coupables sur le mur de tapissage.
void paintIcon(Canvas canvas, Rect rect, {bool background = true, double scale = 1}) {
  canvas.save();
  canvas.translate(rect.center.dx, rect.center.dy);
  canvas.scale(rect.width / 1024);
  if (background) {
    canvas.drawRect(const Rect.fromLTWH(-512, -512, 1024, 1024), Paint()..color = Pal.mustard);
    final p = Paint()
      ..color = const Color(0xFFF0AC17)
      ..strokeWidth = 20;
    for (var i = -2; i <= 2; i++) {
      canvas.drawLine(Offset(-512, i * 205.0), Offset(512, i * 205.0), p);
    }
  }
  canvas.scale(scale);
  final k = Ink(canvas, w: 38, wob: 3, still: true);
  const pose = Pose(t: 1.31, look: Offset(.92, -.1));
  k.draw(
    k.blob(const [Offset(-318, 400), Offset(-372, 40), Offset(-262, -262), Offset(0, -352), Offset(262, -262), Offset(372, 40), Offset(318, 400), Offset(0, 440)]),
    Pal.tomato,
    light: const Offset(-34, -30),
  );
  k.eye(const Offset(-152, -60), 164, pose);
  k.eye(const Offset(164, -60), 178, pose, phase: 4);
  k.stroke(const [Offset(-150, 234), Offset(-90, 200), Offset(-30, 238), Offset(30, 200), Offset(90, 238), Offset(150, 202)]);
  final drop = Path()
    ..moveTo(316, -372)
    ..quadraticBezierTo(420, -232, 316, -196)
    ..quadraticBezierTo(212, -232, 316, -372);
  k.fill(drop, const Color(0xFF8FD8FF));
  k.line(drop, width: 26);
  canvas.restore();
}

/// Tampon d'encre rouge ou verte.
void paintStamp(Canvas canvas, String text, Offset center, double width, {Color color = Pal.tomato, double angle = -.12, double t = 0, Color paper = Pal.paper}) {
  final lines = text.split('\n');
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.rotate(angle);
  canvas.scale(width / 600);
  final h = 96.0 + lines.length * 128;
  final r = Rect.fromCenter(center: Offset.zero, width: 600, height: h);
  final k = Ink(canvas, t: t, w: 18, wob: 2.5);
  k.fill(k.box(r.inflate(12), 34), paper);
  k.line(k.box(r, 28), color: color);
  k.line(k.box(r.deflate(24), 14), color: color, width: 7);
  for (var i = 0; i < lines.length; i++) {
    paintInkText(
      canvas,
      lines[i],
      Offset(0, (i - (lines.length - 1) / 2) * 124),
      size: 138,
      t: t,
      fill: color,
      ink: color,
      outline: .001,
      shadow: Offset.zero,
      wobble: .4,
      maxWidth: 510,
    );
  }
  canvas.restore();
}
