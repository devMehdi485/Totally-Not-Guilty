import 'dart:math' as math;
import 'dart:ui';

/// Palette du jeu. Toutes les couleurs de l'interface et des dessins viennent d'ici.
abstract final class Pal {
  static const ink = Color(0xFF17132B);
  static const night = Color(0xFF221C3E);
  static const paper = Color(0xFFFFF4DC);
  static const cream = Color(0xFFFFE9BD);
  static const mustard = Color(0xFFFFC53D);
  static const tomato = Color(0xFFFF4D3A);
  static const mint = Color(0xFF2FCFA0);
  static const blue = Color(0xFF3D6BFF);
  static const gum = Color(0xFFFF8FC7);
  static const white = Color(0xFFFFFFFF);
}

enum Mood { calm, smug, angry, nervous, panic, sad, happy }

/// État d'un personnage à un instant donné. Une même pose donne toujours la même image.
class Pose {
  const Pose({
    this.t = 0,
    this.talk = 0,
    this.stress = 0,
    this.mood = Mood.calm,
    this.look = Offset.zero,
    this.cracked = false,
  });

  final double t;

  /// Ouverture de la bouche, de 0 à 1.
  final double talk;

  /// Panique, de 0 à 1.
  final double stress;
  final Mood mood;

  /// Direction du regard, chaque axe entre -1 et 1.
  final Offset look;
  final bool cracked;
}

double noise(num a, [num b = 0]) {
  final x = math.sin(a * 12.9898 + b * 78.233) * 43758.5453;
  return x - x.floorToDouble();
}

/// Crayon au trait tremblé. Chaque point est légèrement décalé, et le décalage change
/// quelques fois par seconde : le dessin « bout » comme un dessin animé fait main.
class Ink {
  Ink(this.canvas, {double t = 0, this.wob = 1.5, this.w = 7, bool still = false}) : boil = still ? 0 : (t * 7).floor() % 5;

  final Canvas canvas;
  final int boil;
  final double wob;
  final double w;
  int _n = 0;

  Offset j(Offset p, [double k = 1]) {
    _n++;
    return p + Offset((noise(_n, boil) - .5) * 2 * wob * k, (noise(_n + 71, boil) - .5) * 2 * wob * k);
  }

  Path blob(List<Offset> pts, {bool closed = true, double tension = 1, double jitter = 1}) {
    final p = [for (final o in pts) j(o, jitter)];
    final n = p.length;
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    final last = closed ? n : n - 1;
    for (var i = 0; i < last; i++) {
      final p0 = closed ? p[(i - 1 + n) % n] : p[math.max(0, i - 1)];
      final p1 = p[i];
      final p2 = p[(i + 1) % n];
      final p3 = closed ? p[(i + 2) % n] : p[math.min(n - 1, i + 2)];
      final c1 = p1 + (p2 - p0) * (tension / 6);
      final c2 = p2 - (p3 - p1) * (tension / 6);
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    if (closed) path.close();
    return path;
  }

  Path oval(Offset c, double rx, [double? ry]) {
    ry ??= rx;
    return blob([
      for (var i = 0; i < 10; i++) c + Offset(math.cos(i * math.pi / 5) * rx, math.sin(i * math.pi / 5) * ry),
    ], jitter: math.min(1, math.min(rx, ry) / 34));
  }

  Path poly(List<Offset> pts, {bool closed = true}) {
    final p = [for (final o in pts) j(o)];
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (final o in p.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    if (closed) path.close();
    return path;
  }

  /// Rectangle arrondi, avec coins tremblés.
  Path box(Rect r, [double rad = 18]) {
    final a = [
      j(Offset(r.left + rad, r.top)), j(Offset(r.right - rad, r.top)),
      j(Offset(r.right, r.top + rad)), j(Offset(r.right, r.bottom - rad)),
      j(Offset(r.right - rad, r.bottom)), j(Offset(r.left + rad, r.bottom)),
      j(Offset(r.left, r.bottom - rad)), j(Offset(r.left, r.top + rad)),
    ];
    return Path()
      ..moveTo(a[0].dx, a[0].dy)
      ..lineTo(a[1].dx, a[1].dy)
      ..quadraticBezierTo(r.right, r.top, a[2].dx, a[2].dy)
      ..lineTo(a[3].dx, a[3].dy)
      ..quadraticBezierTo(r.right, r.bottom, a[4].dx, a[4].dy)
      ..lineTo(a[5].dx, a[5].dy)
      ..quadraticBezierTo(r.left, r.bottom, a[6].dx, a[6].dy)
      ..lineTo(a[7].dx, a[7].dy)
      ..quadraticBezierTo(r.left, r.top, a[0].dx, a[0].dy)
      ..close();
  }

  /// Contour en dents de scie : piquants, fourrure, rayons.
  Path spikes(Offset c, double inner, double outer, int n, {double ry = 1, double turn = 0, bool soft = false}) {
    final pts = <Offset>[
      for (var i = 0; i < n * 2; i++)
        c +
            Offset(
              math.cos(turn + i * math.pi / n) * (i.isEven ? outer : inner),
              math.sin(turn + i * math.pi / n) * (i.isEven ? outer : inner) * ry,
            ),
    ];
    return soft ? blob(pts, tension: .7) : poly(pts);
  }

  void fill(Path p, Color c) => canvas.drawPath(p, Paint()..color = c..isAntiAlias = true);

  void line(Path p, {Color color = Pal.ink, double? width}) => canvas.drawPath(
    p,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width ?? w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  /// Forme pleine, ombre portée à l'intérieur, contour.
  void draw(Path p, Color c, {double? width, double shade = .16, Offset light = const Offset(-9, -9), Color ink = Pal.ink}) {
    fill(p, c);
    if (shade > 0) {
      canvas.save();
      canvas.clipPath(p);
      line(p.shift(light), color: Pal.ink.withValues(alpha: shade), width: 26);
      canvas.restore();
    }
    line(p, width: width, color: ink);
  }

  void stroke(List<Offset> pts, {Color color = Pal.ink, double? width}) => line(blob(pts, closed: false), color: color, width: width);

  /// Membre fin, dessiné en deux passes pour garder un contour d'encre.
  void limb(List<Offset> pts, Color c, double width) {
    final p = blob(pts, closed: false);
    line(p, width: width + w * 1.7);
    line(p, color: c, width: width);
  }

  void dot(Offset c, double r, [Color color = Pal.ink]) => fill(oval(c, r), color);

  // --- Visages ----------------------------------------------------------------

  /// L'œil en plastique collé : la signature du jeu. La pupille fuit quand le suspect panique.
  void eye(Offset c, double r, Pose p, {Color white = Pal.white, Color? lid, double phase = 0, double? blinkSeed, bool lashes = false}) {
    final body = oval(c, r);
    fill(body, white);
    final panic = p.cracked || p.stress > .72;
    final shake = panic ? 1.0 : p.stress * .35;
    final spin = p.cracked ? p.t * 9 + phase : 0.0;
    var look = p.look;
    if (p.stress > .3 && !p.cracked) {
      final dart = math.sin(p.t * (1.6 + p.stress * 4) + phase * .2);
      look = Offset((look.dx + dart.sign * p.stress).clamp(-1, 1), look.dy);
    }
    final pr = r * (panic ? .34 : .5);
    var off = Offset(look.dx, look.dy) * (r - pr) * .78;
    if (p.cracked) off = Offset(math.cos(spin), math.sin(spin)) * (r - pr) * .7;
    off += Offset(noise(boil, phase) - .5, noise(boil, phase + 9) - .5) * shake * r * .22;
    dot(c + off, pr);
    dot(c + off + Offset(-pr * .32, -pr * .36), pr * .28, Pal.white);
    canvas.save();
    canvas.clipPath(body);
    final blink = (noise((p.t * 2.2).floor(), 3 + (blinkSeed ?? phase)) > .9 && (p.t * 2.2) % 1 < .32) ? 1.0 : 0.0;
    final drop = math.max(
      blink,
      switch (p.mood) {
        Mood.smug => .46,
        Mood.calm => .16,
        Mood.sad => .3,
        Mood.angry => .3,
        _ => 0.0,
      },
    );
    if (drop > 0 && !panic) {
      final tilt = switch (p.mood) {
        Mood.angry => (phase == 0 ? .5 : -.5),
        Mood.sad => (phase == 0 ? -.4 : .4),
        _ => 0.0,
      };
      final y = c.dy - r + 2 * r * drop;
      final lidPath = Path()
        ..moveTo(c.dx - r * 1.3, c.dy - r * 1.4)
        ..lineTo(c.dx + r * 1.3, c.dy - r * 1.4)
        ..lineTo(c.dx + r * 1.3, y + tilt * r)
        ..lineTo(c.dx - r * 1.3, y - tilt * r)
        ..close();
      fill(lidPath, lid ?? const Color(0xFFE8DCC8));
      if (blink == 1) stroke([c + Offset(-r * .75, r * .1), c + Offset(0, r * .38), c + Offset(r * .75, r * .1)], width: w * .8);
      line(Path()..moveTo(c.dx - r * 1.3, y - tilt * r)..lineTo(c.dx + r * 1.3, y + tilt * r), width: w * .7);
    }
    canvas.restore();
    line(body, width: w * .85);
    if (lashes) {
      for (var i = 0; i < 3; i++) {
        final a = -math.pi / 2 + (phase == 0 ? -1 : 1) * (.35 + i * .33);
        final d = Offset(math.cos(a), math.sin(a));
        stroke([c + d * r, c + d * r * 1.38], width: w * .7);
      }
    }
  }

  void eyes(Offset c, double gap, double r, Pose p, {Color? lid, bool lashes = false, double skew = 1}) {
    final seed = (gap * 7 + r * 13).roundToDouble();
    eye(c - Offset(gap / 2, 0), r, p, lid: lid, lashes: lashes, blinkSeed: seed);
    eye(c + Offset(gap / 2, 0), r * skew, p, lid: lid, phase: 4, lashes: lashes, blinkSeed: seed);
  }

  void mouth(Offset c, double width, Pose p, {Color lip = Pal.ink, double lipWidth = 0}) {
    final m = p.mood;
    final open = p.talk;
    final h = width * .5;
    if (p.cracked || (p.stress > .72 && open < .1)) {
      // Cri ondulé, toutes dents dehors.
      final gape = h * (p.cracked ? .7 + .5 * (.5 + .5 * math.sin(p.t * 17)) : .32);
      final path = blob([
        for (var i = 0; i <= 6; i++) c + Offset(-h + i * h / 3, -gape * .6 + (i.isOdd ? -4 : 4)),
        for (var i = 6; i >= 0; i--) c + Offset(-h + i * h / 3, gape + (i.isOdd ? 5 : -5)),
      ], tension: .8);
      fill(path, const Color(0xFF5A1028));
      canvas.save();
      canvas.clipPath(path);
      fill(Path()..addRect(Rect.fromLTRB(c.dx - h, c.dy - gape, c.dx + h, c.dy - gape * .25)), Pal.white);
      fill(Path()..addOval(Rect.fromCenter(center: c + Offset(0, gape), width: width * .6, height: gape * 1.1)), Pal.tomato);
      canvas.restore();
      line(path);
      return;
    }
    if (open > .08) {
      final o = h * (.25 + open * .85);
      final path = blob([
        c + Offset(-h * .75, -o * .15), c + Offset(0, -o * .42), c + Offset(h * .75, -o * .15),
        c + Offset(h * .55, o * .75), c + Offset(0, o), c + Offset(-h * .55, o * .75),
      ]);
      fill(path, const Color(0xFF5A1028));
      canvas.save();
      canvas.clipPath(path);
      fill(Path()..addOval(Rect.fromCenter(center: c + Offset(0, o), width: width * .6, height: o * .9)), Pal.tomato);
      canvas.restore();
      if (lipWidth > 0) line(path, color: lip, width: lipWidth + w);
      line(path, width: w * .8);
      return;
    }
    final curve = switch (m) {
      Mood.happy => .55,
      Mood.smug => .34,
      Mood.calm => .16,
      Mood.nervous => 0.0,
      Mood.panic => -.1,
      Mood.angry => -.34,
      Mood.sad => -.5,
    };
    final pts = m == Mood.nervous || m == Mood.panic
        ? [for (var i = 0; i <= 6; i++) c + Offset(-h * .8 + i * h * .8 / 3, i.isOdd ? -5 : 5)]
        : [c + Offset(-h * .8, -h * curve * .5), c + Offset(0, h * curve * .6), c + Offset(h * .8, -h * curve * (m == Mood.smug ? 1.6 : .5))];
    if (lipWidth > 0) stroke(pts, color: lip, width: lipWidth + w * 1.6);
    stroke(pts);
  }

  void cheeks(Offset c, double gap, double r, [Color color = const Color(0x66FF4D3A)]) {
    fill(Path()..addOval(Rect.fromCenter(center: c - Offset(gap / 2, 0), width: r * 2, height: r * 1.3)), color);
    fill(Path()..addOval(Rect.fromCenter(center: c + Offset(gap / 2, 0), width: r * 2, height: r * 1.3)), color);
  }

  /// Gouttes de sueur qui perlent puis tombent.
  void sweat(Rect zone, Pose p) {
    if (p.stress < .4) return;
    final n = p.cracked ? 9 : (2 + (p.stress - .4) * 9).round();
    for (var i = 0; i < n; i++) {
      final speed = .5 + noise(i, 5) * .5;
      final life = (p.t * speed + noise(i, 2)) % 1;
      final side = i.isEven ? -1 : 1;
      final x = zone.center.dx + side * (zone.width / 2) * (.72 + noise(i, 8) * .42 + life * (p.cracked ? .5 : .1));
      final y = zone.top + zone.height * (p.cracked ? (life * 1.5 - .5 + life * life * .8) : life * 1.1);
      final r = 7.0 + noise(i, 4) * 6;
      final drop = Path()
        ..moveTo(x, y - r * 1.7)
        ..quadraticBezierTo(x + r * 1.2, y, x, y + r * .8)
        ..quadraticBezierTo(x - r * 1.2, y, x, y - r * 1.7);
      fill(drop, const Color(0xFF8FD8FF).withValues(alpha: 1 - life * life));
      line(drop, width: 3.5, color: Pal.ink.withValues(alpha: 1 - life * life));
    }
  }
}
