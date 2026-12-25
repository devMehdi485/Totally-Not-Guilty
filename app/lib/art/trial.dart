import 'dart:math' as math;

import 'package:flutter/painting.dart';

import 'brand.dart';
import 'ink.dart';
import 'suspects.dart';

/// Ce qu'il faut savoir pour rejouer le procès : l'écran, l'image et le clip partagent ce dessin.
class TrialShow {
  const TrialShow({
    required this.suspects,
    required this.names,
    required this.caseTitle,
    required this.french,
    this.accused,
    this.correct = false,
    this.culprit,
    this.quote = '',
    this.escape = '',
    this.rank = '',
    this.site = '',
  });

  final List<String> suspects;
  final Map<String, String> names;
  final String caseTitle;
  final bool french;
  final String? accused;
  final bool correct;
  final String? culprit;
  final String quote, escape, rank, site;

  String get cry => french ? 'COUPABLE !' : 'GUILTY!';
}

enum Act { sweep, slam, end }

/// Durées du clip partagé, en secondes.
const clipSweep = 2.6, clipSlam = 5.2, clipEnd = 1.7;
const clipLength = clipSweep + clipSlam + clipEnd;

/// Dessine l'instant [t] du clip complet.
void paintClip(Canvas canvas, Size size, TrialShow show, double t) {
  if (t < clipSweep) return paintTrial(canvas, size, show, Act.sweep, t, clock: t, clip: true);
  if (t < clipSweep + clipSlam) return paintTrial(canvas, size, show, Act.slam, t - clipSweep, clock: t, clip: true);
  paintTrial(canvas, size, show, Act.end, t - clipSweep - clipSlam, clock: t, clip: true);
}

double _ease(double x) => 1 - math.pow(1 - x.clamp(0, 1), 3).toDouble();
double _back(double x) {
  final v = x.clamp(0.0, 1.0) - 1;
  return 1 + 2.7 * v * v * v + 1.7 * v * v;
}

/// Position du projecteur pendant le suspense : il hésite, accélère, repart.
double sweepX(double t, int n) => (n - 1) / 2 + math.sin(t * (2.6 + math.min(t, 4) * .5)) * (n - 1) / 2 * 1.08;

void paintTrial(Canvas canvas, Size size, TrialShow show, Act act, double t, {required double clock, double talk = 0, bool clip = false, bool prompt = false, bool calm = false}) {
  final tall = size.height > size.width * 1.05;
  // Repère interne : 1080 de large en portrait, 1080 de haut en paysage.
  final unit = tall ? size.width / 1080 : size.height / 1080;
  final w = size.width / unit, h = size.height / unit;
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  canvas.scale(unit);
  if (act == Act.end) {
    _end(canvas, w, h, show, t, clock);
    canvas.restore();
    return;
  }
  final n = show.suspects.length;
  final floor = act == Act.sweep ? (tall ? h * .74 : h * .79) : (tall ? h * .6 : h * .86);
  final accused = show.accused;

  if (act == Act.sweep || accused == null) {
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Pal.ink);
    _curtains(canvas, w, h, clock);
    canvas.drawRect(Rect.fromLTWH(0, floor, w, h - floor), Paint()..color = const Color(0xFF3A2A63));
    final figure = tall ? w * .45 : math.min(w / n, h * .56);
    final step = tall ? w * .3 : math.min(w / n, h * .56);
    // En vertical, photo de groupe : le suspect du milieu monte sur un podium.
    double lift(num i) => tall ? h * .155 * (1 - (i - (n - 1) / 2).abs()).clamp(0.0, 1.0) : 0;
    final x0 = w / 2 - (n - 1) / 2 * step;
    final spot = sweepX(t, n);
    final sx = x0 + spot * step;
    final top = Offset(w / 2 + (sx - w / 2) * .25, -60);
    final ground = floor - lift(spot);
    final cone = Path()
      ..moveTo(top.dx - 30, top.dy)
      ..lineTo(top.dx + 30, top.dy)
      ..lineTo(sx + figure * .52, ground + 30)
      ..lineTo(sx - figure * .52, ground + 30)
      ..close();
    canvas.drawPath(cone, Paint()..color = const Color(0x44FFF3A6));
    if (tall && n == 3) {
      final box = Ink(canvas, t: calm ? 0 : clock, w: 9);
      box.draw(box.box(Rect.fromLTRB(w * .5 - 190, floor - lift(1), w * .5 + 190, floor + 4), 18), const Color(0xFF6B4BC9));
    }
    canvas.drawOval(Rect.fromCenter(center: Offset(sx, ground + 24), width: figure * 1.1, height: 86), Paint()..color = const Color(0x88FFF3A6));
    // Le fond d'abord, les bords ensuite.
    for (final i in [for (var i = 0; i < n; i++) i]..sort((a, b) => lift(b).compareTo(lift(a)))) {
      final x = x0 + i * step;
      final near = (1 - (spot - i).abs()).clamp(0.0, 1.0);
      final box = Rect.fromCenter(center: Offset(x, floor - lift(i) - figure * .6 + 14), width: figure, height: figure * 1.2);
      paintSuspect(canvas, box, show.suspects[i], Pose(t: clock + i, stress: .35 + near * .5, mood: near > .5 ? Mood.panic : Mood.nervous, look: Offset((spot - i).clamp(-1, 1).toDouble(), -.3)), still: calm);
      _plate(canvas, show.names[show.suspects[i]] ?? '', Offset(tall ? w / 2 + (i - (n - 1) / 2) * w / n : x, floor + (tall ? 62 : 46)), tall ? w / n * .94 : step * .94, near > .5 ? Pal.mustard : Pal.paper);
    }
    _audience(canvas, w, h, clock, Offset((sx - w / 2) / w, -.6));
    paintInkText(canvas, show.french ? 'ET LE COUPABLE EST…' : 'AND THE CULPRIT IS…', Offset(w / 2, tall ? h * .115 : h * .1), size: tall ? 104 : 96, t: clock, fill: Pal.paper, maxWidth: w * .9);
    if (prompt) {
      final beat = 1 + math.sin(clock * 9) * .035;
      canvas.save();
      canvas.translate(w / 2, tall ? h * .205 : h * .225);
      canvas.scale(beat);
      paintInkText(canvas, show.french ? 'CRIE « COUPABLE ! »' : 'SHOUT “GUILTY!”', Offset.zero, size: tall ? 92 : 84, t: clock + 2, fill: Pal.mustard, maxWidth: w * .86);
      canvas.restore();
    }
    canvas.restore();
    return;
  }

  // --- Le verdict tombe ---------------------------------------------------------
  final color = suspectColors[accused] ?? Pal.tomato;
  final shake = calm ? 0.0 : math.max(0, .55 - t) * 46;
  canvas.translate((noise((clock * 40).floor(), 1) - .5) * shake * 2, (noise((clock * 40).floor(), 2) - .5) * shake * 2);
  final flipAt = show.correct ? double.infinity : 1.5;
  final flipped = t > flipAt;
  final bg = flipped ? Pal.mint : color;
  canvas.drawRect(Rect.fromLTWH(-60, -60, w + 120, h + 120), Paint()..color = Color.lerp(bg, Pal.ink, .12)!);
  // Rayons.
  final c = Offset(w / 2, tall ? h * .4 : h * .5);
  final reach = math.sqrt(w * w + h * h);
  final rays = Path();
  for (var i = 0; i < 14; i++) {
    final a = i * math.pi / 7 + (calm ? 0 : clock * .22);
    rays
      ..moveTo(c.dx, c.dy)
      ..lineTo(c.dx + math.cos(a) * reach, c.dy + math.sin(a) * reach)
      ..lineTo(c.dx + math.cos(a + .22) * reach, c.dy + math.sin(a + .22) * reach)
      ..close();
  }
  canvas.drawPath(rays, Paint()..color = Color.lerp(bg, Pal.white, .28)!);
  final k = Ink(canvas, t: calm ? 0 : clock, w: 9);
  k.draw(k.blob([Offset(-60, floor + 40), Offset(w / 2, floor - 10), Offset(w + 60, floor + 40), Offset(w + 60, h + 80), Offset(-60, h + 80)]), Pal.ink, shade: 0);

  // L'accusé, en très gros.
  final grow = _back(t / .42);
  final big = (tall ? math.min(w * .8, h * .42) : h * .74) * (.45 + .55 * grow);
  final panic = show.correct;
  final center = Offset(tall ? w / 2 : w * (flipped ? .4 : .5), floor - big * .56 + 26);
  paintSuspect(
    canvas,
    Rect.fromCenter(center: center, width: big, height: big * 1.2),
    accused,
    Pose(
      t: clock,
      talk: clip && t > 1.1 ? (.45 + .5 * math.sin(clock * 17) * math.sin(clock * 5.3)).clamp(0, 1).toDouble() : talk,
      stress: panic || !flipped ? 1 : 0,
      cracked: panic && !calm && t < 3.4,
      mood: panic ? Mood.panic : (flipped ? Mood.smug : Mood.panic),
      look: Offset(math.sin(clock * 2) * .5, 0),
    ),
    still: calm,
  );

  // Le vrai coupable s'enfuit, tranquille.
  if (flipped && show.culprit != null && show.culprit != accused) {
    final u = (t - flipAt - .5) / 2.6;
    if (u > 0) {
      final fw = tall ? 270.0 : 290.0;
      final hop = u < 1 ? (math.sin(clock * 16)).abs() * 40 : 0.0;
      final pos = Offset((tall ? w * .83 : w * .84) + (1 - _ease(u)) * w * .4, tall ? h * .905 : h * .66);
      paintSuspect(canvas, Rect.fromCenter(center: pos - Offset(0, hop), width: fw, height: fw * 1.2), show.culprit!, Pose(t: clock, mood: Mood.happy, talk: u > 1 ? .4 : 0), still: calm);
      if (u > .9 && show.escape.isNotEmpty) {
        final r = tall ? Rect.fromLTWH(w * .05, h * .86, w * .6, h * .11) : Rect.fromLTWH(w * .66, h * .06, w * .31, h * .3);
        _bubble(canvas, r, show.escape, 42, clock, tail: tall ? const Offset(1, .3) : const Offset(.5, 1));
      }
    }
  }

  // Tampons.
  void stamp(String text, double since, Color tint, Offset at, double width, double angle) {
    if (since < 0) return;
    final s = since < .16 ? 3.4 - 2.4 * (since / .16) : 1 + math.sin(since * 40) * .03 * math.exp(-since * 9);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(s);
    paintStamp(canvas, text, Offset.zero, width, color: tint, angle: angle, t: calm ? 0 : clock);
    canvas.restore();
  }

  final stampAt = tall ? Offset(w * .5, h * .1) : Offset(w * .2, h * .24);
  final stampW = tall ? w * .72 : w * .31;
  if (!flipped) stamp(show.cry, t - .12, Pal.tomato, stampAt, stampW, -.09);
  if (flipped) stamp('TOTALLY\nNOT GUILTY', t - flipAt, const Color(0xFF0E8F6C), tall ? Offset(w * .5, h * .1) : stampAt, tall ? w * .58 : stampW, -.07);

  if (panic && !calm) _confetti(canvas, w, h, t);
  _plate(canvas, show.names[accused] ?? '', Offset(center.dx, floor + (tall ? 58 : 46)), tall ? w * .8 : w * .36, Pal.mustard, size: tall ? 62 : 52);
  if (show.quote.isNotEmpty && t > (panic ? .9 : flipAt + .4)) {
    final r = tall ? Rect.fromLTWH(w * .06, floor + 160, w * .88, h * .84 - floor - 160) : Rect.fromLTWH(w * .03, h * .5, w * .27, h * .4);
    _bubble(canvas, r, show.quote, tall ? 60 : 42, clock, tail: tall ? const Offset(.5, 0) : const Offset(1, .3));
  }
  // Le nom du jeu reste à l'écran : on filme autant le téléphone qu'on partage le clip.
  if (tall && !flipped && show.correct) {
    paintLogo(canvas, clip ? Rect.fromLTWH(w * .06, h * .845, w * .5, h * .13) : Rect.fromLTWH(w * .2, h * .85, w * .6, h * .15), clock, look: const Offset(.9, 0));
  }
  if (t < .3 && !calm) canvas.drawRect(Rect.fromLTWH(-60, -60, w + 120, h + 120), Paint()..color = Pal.white.withValues(alpha: 1 - t / .3));
  canvas.restore();
}

void _curtains(Canvas canvas, double w, double h, double t) {
  final k = Ink(canvas, t: t, w: 9);
  for (var i = 0; i < 7; i++) {
    final x = w * i / 7;
    canvas.drawRect(Rect.fromLTWH(x, 0, w / 14, h), Paint()..color = const Color(0xFF251C4A));
  }
  for (final s in [1.0, -1.0]) {
    final x = s > 0 ? 0.0 : w;
    k.draw(k.blob([Offset(x - 40 * s, -40), Offset(x + w * .17 * s, -40), Offset(x + w * .11 * s, h * .28), Offset(x + w * .03 * s, h * .5), Offset(x + w * .05 * s, h * .8), Offset(x - 40 * s, h * .8)]), const Color(0xFFB3223F));
  }
  k.draw(k.blob([const Offset(-40, -60), Offset(w + 40, -60), Offset(w + 40, 50), for (var i = 6; i >= 0; i--) Offset(w * i / 6, i.isEven ? 40 : 92), const Offset(-40, 50)]), const Color(0xFFD62E4E));
}

/// Le public : des paires d'yeux dans le noir.
void _audience(Canvas canvas, double w, double h, double t, Offset look) {
  final k = Ink(canvas, t: t, w: 7);
  final n = (w / 190).round();
  for (var i = 0; i < n; i++) {
    final x = (i + .5) * w / n + (noise(i, 3) - .5) * 40;
    final y = h - 46 - noise(i, 5) * 34 + math.sin(t * 3 + i) * 5;
    k.draw(k.blob([Offset(x - 92, h + 70), Offset(x - 78, y + 10), Offset(x, y - 56), Offset(x + 78, y + 10), Offset(x + 92, h + 70)]), const Color(0xFF0E0B1E), shade: 0);
    k.eyes(Offset(x, y + 4), 56, 24, Pose(t: t + i * 3, mood: Mood.happy, look: Offset(((look.dx + .5) * w - x) / w * 2, look.dy)));
  }
}

void _plate(Canvas canvas, String name, Offset c, double maxWidth, Color color, {double size = 38}) {
  final tp = TextPainter(
    text: TextSpan(text: name, style: TextStyle(fontFamily: 'Bagel Fat One', fontSize: size, height: 1.05, color: Pal.ink)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: 2,
  )..layout(maxWidth: maxWidth - 40);
  final r = Rect.fromCenter(center: c, width: tp.width + 48, height: tp.height + 24);
  final k = Ink(canvas, w: 7, wob: 1, still: true);
  k.fill(k.box(r, 16), color);
  k.line(k.box(r, 16));
  tp.paint(canvas, r.center - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

void _bubble(Canvas canvas, Rect r, String text, double size, double t, {required Offset tail}) {
  late TextPainter tp;
  // Le texte rétrécit jusqu'à tenir dans la bulle.
  for (var s = size; ; s -= 2) {
    tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontFamily: 'Gabarito', fontSize: s, height: 1.16, color: Pal.ink, fontWeight: FontWeight.w700, fontVariations: const [FontVariation('wght', 700)]),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: r.width - 64);
    if (tp.height <= r.height - 44 || s <= 18) break;
    tp.dispose();
  }
  final box = Rect.fromCenter(center: tail.dy == 0 ? Offset(r.center.dx, r.top + (tp.height + 48) / 2) : r.center, width: r.width, height: tp.height + 48);
  final k = Ink(canvas, t: t, w: 8, wob: 1.2);
  final tip = Offset(box.left + box.width * tail.dx, box.top + box.height * tail.dy);
  final spike = tail.dy == 0
      ? [tip + const Offset(-36, 22), tip + const Offset(8, -44), tip + const Offset(40, 22)]
      : tail.dy == 1
      ? [tip + const Offset(-30, -22), tip + const Offset(30, 40), tip + const Offset(34, -22)]
      : [tip + const Offset(-22, -26), tip + const Offset(46, 4), tip + const Offset(-22, 34)];
  k.line(k.poly(spike), width: 16);
  k.line(k.box(box, 34), width: 16);
  k.fill(k.poly(spike), Pal.white);
  k.fill(k.box(box, 34), Pal.white);
  tp.paint(canvas, box.center - Offset(tp.width / 2, tp.height / 2));
  tp.dispose();
}

void _confetti(Canvas canvas, double w, double h, double t) {
  const tints = [Pal.mustard, Pal.mint, Pal.gum, Pal.blue, Pal.white, Pal.tomato];
  for (var i = 0; i < 70; i++) {
    final side = i.isEven ? 0.0 : w;
    final vx = (i.isEven ? 1 : -1) * (180 + noise(i, 1) * 620);
    final vy = -(900 + noise(i, 2) * 900);
    final tt = t - .1 - noise(i, 9) * .25;
    if (tt < 0) continue;
    // Le frottement transforme l'explosion en pluie lente.
    final drag = (1 - math.exp(-tt * 1.9)) / 1.9;
    final x = side + vx * drag * 1.7 + math.sin(tt * 3 + i) * 26;
    final y = h * .72 + vy * drag + 170 * tt * 1.2;
    if (y > h + 40) continue;
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(tt * (3 + noise(i, 4) * 5) + i);
    canvas.scale(1, math.cos(tt * 7 + i));
    final r = Rect.fromCenter(center: Offset.zero, width: 30, height: 19);
    canvas.drawRect(r, Paint()..color = tints[i % 6]);
    canvas.drawRect(
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Pal.ink,
    );
    canvas.restore();
  }
}

void _end(Canvas canvas, double w, double h, TrialShow show, double t, double clock) {
  canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = Pal.blue);
  paintHeightChart(canvas, Size(w, h), line: const Color(0x33FFFFFF), step: 110);
  final tall = h > w;
  final s = _back(t / .4);
  canvas.save();
  canvas.translate(w / 2, h * (tall ? .38 : .4));
  canvas.scale(.6 + .4 * s);
  paintLogo(canvas, Rect.fromCenter(center: Offset.zero, width: tall ? w * .88 : w * .5, height: h * .5), clock, look: Offset(t % 1 < .5 ? .9 : -.9, 0));
  canvas.restore();
  paintInkText(canvas, show.french ? 'ET TOI, TU LES CROIS ?' : 'WOULD YOU BELIEVE THEM?', Offset(w / 2, h * (tall ? .62 : .75)), size: 72, t: clock, fill: Pal.mustard, maxWidth: w * .86);
  if (show.site.isNotEmpty) _plate(canvas, show.site, Offset(w / 2, h * (tall ? .7 : .87)), w * .8, Pal.paper, size: 46);
}

/// Image à partager : le verdict, la réplique et le nom du jeu.
void paintPoster(Canvas canvas, Size size, TrialShow show) {
  paintTrial(canvas, size, show, Act.slam, show.correct ? 2.2 : 5, clock: 2.2, clip: true);
  final u = size.width / 1080;
  canvas.save();
  canvas.scale(u);
  final h = size.height / u;
  if (show.rank.isNotEmpty) {
    final k = Ink(canvas, w: 9, still: true);
    final c = show.correct ? Offset(860, h * .91) : Offset(1080 - 128, h * .23);
    k.draw(k.spikes(c, 88, 110, 14), Pal.mustard);
    paintInkText(canvas, show.rank, c, size: 118, t: 1, fill: Pal.paper);
  }
  canvas.restore();
}
