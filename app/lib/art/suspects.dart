import 'dart:math' as math;
import 'dart:ui';

import 'ink.dart';

/// Chaque suspect se dessine dans une boîte de 400 × 480, posé sur y = 470.
const suspectBox = Size(400, 480);

typedef SuspectArt = void Function(Ink k, Pose p);

/// Couleur dominante de chaque suspect : fond de scène, onglets, votes.
const suspectColors = <String, Color>{
  'rosa': Color(0xFFFF8FC7),
  'kipik': Color(0xFF7C5CFF),
  'fork': Color(0xFF5EC8E5),
  'turbo': Color(0xFFFF7A2F),
  'yetina': Color(0xFF9AB8FF),
  'carl': Color(0xFF6CC644),
  'solange': Color(0xFFFFB020),
  'zblorg': Color(0xFFB56CFF),
  'bajoues': Color(0xFF8FA05A),
  'plumeone': Color(0xFF6D8299),
  'mamie': Color(0xFFFF5C8A),
  'fredo': Color(0xFF38C6C0),
};

const suspectArt = <String, SuspectArt>{
  'rosa': _rosa,
  'kipik': _kipik,
  'fork': _fork,
  'turbo': _turbo,
  'yetina': _yetina,
  'carl': _carl,
  'solange': _solange,
  'zblorg': _zblorg,
  'bajoues': _bajoues,
  'plumeone': _plumeone,
  'mamie': _mamie,
  'fredo': _fredo,
};

/// Peint un suspect dans [rect], avec respiration, tremblement de panique et rebond de parole.
void paintSuspect(Canvas canvas, Rect rect, String id, Pose p, {bool still = false}) {
  final scale = math.min(rect.width / suspectBox.width, rect.height / suspectBox.height);
  canvas.save();
  canvas.translate(rect.center.dx, rect.bottom - 10 * scale);
  canvas.scale(scale);
  if (!still) {
    final breath = math.sin(p.t * 2.4) * .012;
    final bounce = p.talk * .045;
    final shake = p.cracked ? 1.0 : math.max(0, p.stress - .55) * .9;
    canvas.translate(math.sin(p.t * 47) * 9 * shake, math.cos(p.t * 39) * 4 * shake);
    canvas.rotate(math.sin(p.t * (p.cracked ? 21 : 1.3)) * (p.cracked ? .06 : .012));
    canvas.scale(1 - breath - bounce * .6, 1 + breath + bounce);
  }
  canvas.translate(-200, -470);
  final k = Ink(canvas, t: p.t, still: still);
  suspectArt[id]!(k, p);
  canvas.restore();
}

Offset _o(double x, double y) => Offset(x, y);

// --- Le marié a fait POP -------------------------------------------------------

void _rosa(Ink k, Pose p) {
  const green = Color(0xFF3DBE6C);
  final sway = math.sin(p.t * 1.7) * 6;
  // Voile derrière.
  k.draw(k.blob([_o(200, 40), _o(300, 90), _o(352 + sway, 300), _o(330 + sway, 420), _o(70 + sway, 420), _o(48 + sway, 300), _o(100, 90)]), const Color(0xFFF4F0FF), shade: .08);
  // Bras.
  k.draw(k.blob([_o(130, 300), _o(72, 292), _o(52, 240), _o(62, 196 - p.talk * 12), _o(92, 196 - p.talk * 12), _o(98, 246), _o(134, 254)]), green);
  k.draw(k.blob([_o(270, 280), _o(328, 268), _o(350, 214), _o(340, 172 + p.talk * 10), _o(310, 174 + p.talk * 10), _o(304, 226), _o(268, 234)]), green);
  // Corps.
  k.draw(k.blob([_o(200, 76), _o(262, 104), _o(282, 190), _o(282, 320), _o(268, 400), _o(132, 400), _o(118, 320), _o(118, 190), _o(138, 104)]), green);
  for (final x in [160.0, 200.0, 240.0]) {
    k.stroke([_o(x, 330), _o(x, 372)], color: const Color(0xFF238A4C), width: 5);
  }
  for (final s in [_o(140, 140), _o(262, 150), _o(134, 250), _o(268, 262), _o(150, 336), _o(252, 338), _o(66, 222), _o(334, 200)]) {
    k.stroke([s - const Offset(8, 5), s, s - const Offset(-7, 8)], width: 4.5);
  }
  // Pot.
  k.draw(k.poly([_o(118, 392), _o(282, 392), _o(264, 470), _o(136, 470)]), const Color(0xFFE2703A));
  k.draw(k.box(const Rect.fromLTWH(104, 376, 192, 34), 10), const Color(0xFFF08A4B));
  // Visage.
  k.cheeks(_o(200, 252), 122, 17, const Color(0x88FF5C9A));
  k.eyes(_o(200, 196), 78, 33, p, lid: const Color(0xFF7FDB9E), lashes: true);
  k.mouth(_o(200, 270), 74, p, lip: const Color(0xFFE8307A), lipWidth: 9);
  // Couronne de fleurs.
  for (var i = 0; i < 5; i++) {
    final c = _o(136 + i * 32, 92 - math.sin(i * math.pi / 4) * 32);
    k.draw(k.spikes(c, 11, 21, 5, soft: true, turn: i.toDouble()), i.isEven ? Pal.gum : Pal.white, width: 5, shade: 0);
    k.dot(c, 6, Pal.mustard);
  }
  k.sweat(const Rect.fromLTWH(110, 150, 180, 190), p);
}

void _kipik(Ink k, Pose p) {
  const brown = Color(0xFF8A5A3C);
  const cream = Color(0xFFFFE3B8);
  final beat = math.sin(p.t * 7).abs() * 5;
  final puff = p.cracked ? 26.0 : p.stress * 14;
  k.draw(k.spikes(_o(200, 270), 142, 182 + puff, 19, ry: .98, turn: .05), brown);
  k.draw(k.spikes(_o(200, 262), 104, 128 + puff * .5, 15, turn: .2), const Color(0xFF6F442B), shade: 0, width: 5);
  // Pattes et corps.
  k.draw(k.oval(_o(150, 456), 34, 17), cream);
  k.draw(k.oval(_o(250, 456), 34, 17), cream);
  k.draw(k.blob([_o(200, 170), _o(286, 210), _o(300, 300), _o(270, 410), _o(200, 442), _o(130, 410), _o(100, 300), _o(114, 210)]), cream);
  k.limb([_o(112, 350), _o(78, 372), _o(84, 340 - beat * 3)], cream, 24);
  k.limb([_o(288, 350), _o(326, 366), _o(332, 326 + beat * 3)], cream, 24);
  // Médaillon vinyle.
  k.stroke([_o(140, 346), _o(200, 396), _o(260, 346)], color: Pal.mustard, width: 9);
  k.draw(k.oval(_o(200, 402), 29), Pal.ink, shade: 0);
  k.dot(_o(200, 402), 11, Pal.tomato);
  // Visage.
  k.cheeks(_o(200, 300), 146, 18);
  k.eyes(_o(200, 238), 86, 36, p, lid: const Color(0xFFC98E63));
  k.dot(_o(200, 280), 14);
  k.dot(_o(195, 275), 4, Pal.white);
  k.mouth(_o(200, 316), 66, p);
  // Casque.
  k.line(k.blob([_o(84, 236), _o(98, 130 - beat), _o(200, 84 - beat), _o(302, 130 - beat), _o(316, 236)], closed: false), width: 32);
  k.line(k.blob([_o(84, 236), _o(98, 130 - beat), _o(200, 84 - beat), _o(302, 130 - beat), _o(316, 236)], closed: false), color: const Color(0xFF7C5CFF), width: 18);
  k.draw(k.box(Rect.fromLTWH(54, 204 - beat * .4, 48, 84), 20), Pal.mint);
  k.draw(k.box(Rect.fromLTWH(298, 204 - beat * .4, 48, 84), 20), Pal.mint);
  k.sweat(const Rect.fromLTWH(110, 200, 180, 170), p);
}

void _fork(Ink k, Pose p) {
  const silver = Color(0xFFD5DEEA);
  const shadow = Color(0xFF9FB0C6);
  final lean = math.sin(p.t * 1.1) * 4;
  // Manche.
  k.draw(k.blob([_o(176, 270), _o(224, 270), _o(222, 360), _o(236, 440), _o(228, 468), _o(172, 468), _o(164, 440), _o(178, 360)]), silver);
  k.stroke([_o(200, 390), _o(200, 440)], color: shadow, width: 7);
  // Bras gantés.
  k.limb([_o(182, 330), _o(118, 352), _o(112, 306 + lean)], shadow, 9);
  k.limb([_o(218, 330), _o(286, 346), _o(300, 300 - p.talk * 24)], shadow, 9);
  k.draw(k.oval(_o(112, 296 + lean), 19), Pal.white, shade: .08);
  k.draw(k.oval(_o(302, 288 - p.talk * 24), 19), Pal.white, shade: .08);
  k.stroke([_o(302, 272 - p.talk * 24), _o(306, 248 - p.talk * 24)], width: 15);
  k.stroke([_o(302, 272 - p.talk * 24), _o(306, 248 - p.talk * 24)], color: Pal.white, width: 7);
  // Dents.
  for (var i = 0; i < 4; i++) {
    final x = 116.0 + i * 47;
    final bend = p.cracked ? math.sin(p.t * 19 + i) * 14 : 0.0;
    k.draw(k.blob([_o(x, 160), _o(x + 2 + bend, 70), _o(x + 13 + bend, 40), _o(x + 25 + bend, 70), _o(x + 27, 160)]), silver);
  }
  // Tête.
  k.draw(k.blob([_o(108, 138), _o(200, 130), _o(292, 138), _o(292, 220), _o(254, 282), _o(200, 296), _o(146, 282), _o(108, 220)]), silver);
  k.stroke([_o(126, 154), _o(124, 206)], color: Pal.white, width: 9);
  // Visage : monocle et moustache.
  k.eyes(_o(200, 190), 82, 30, p, lid: shadow);
  k.line(k.oval(_o(241, 190), 40), color: Pal.mustard, width: 9);
  k.stroke([_o(280, 200), _o(300, 240), _o(288, 284)], color: Pal.mustard, width: 4);
  k.stroke([_o(140, 146), _o(174, 142)], width: 9);
  k.stroke([_o(222, 132), _o(262, 134)], width: 9);
  k.mouth(_o(200, 262), 50, p);
  k.fill(k.blob([_o(200, 236), _o(232, 226), _o(256, 242), _o(230, 250), _o(200, 246), _o(170, 250), _o(144, 242), _o(168, 226)]), Pal.ink);
  // Nœud papillon.
  k.draw(k.poly([_o(200, 312), _o(150, 290), _o(150, 340)]), Pal.tomato, width: 6);
  k.draw(k.poly([_o(200, 312), _o(250, 290), _o(250, 340)]), Pal.tomato, width: 6);
  k.draw(k.oval(_o(200, 313), 13), const Color(0xFFC9301F), width: 5, shade: 0);
  k.sweat(const Rect.fromLTWH(110, 140, 180, 170), p);
}

// --- Flaque au sauna -------------------------------------------------------------

void _turbo(Ink k, Pose p) {
  const body = Color(0xFFFF6A2B);
  const dark = Color(0xFFD94A12);
  final pump = math.sin(p.t * 5) * 10;
  // Câble.
  k.stroke([_o(206, 456), _o(268, 470), _o(330, 440), _o(368, 466), _o(392, 430)], width: 11);
  // Souffle.
  if (p.talk > .1 || p.cracked) {
    for (var i = 0; i < 3; i++) {
      final a = (p.t * 2 + i / 3) % 1;
      k.stroke([_o(352 + a * 40, 140 + i * 34), _o(366 + a * 40, 134 + i * 34), _o(382 + a * 40, 142 + i * 34)], color: Pal.tomato.withValues(alpha: 1 - a), width: 8);
    }
  }
  // Manche.
  k.draw(k.box(const Rect.fromLTWH(160, 280, 78, 186), 26), dark);
  k.draw(k.box(const Rect.fromLTWH(184, 336, 30, 56), 12), Pal.paper, width: 5, shade: 0);
  k.dot(_o(199, 352), 7, Pal.tomato);
  // Bras musclés.
  k.limb([_o(166, 350), _o(92, 372), _o(70, 300 + pump)], body, 27);
  k.draw(k.oval(_o(102, 352), 30, 25), body, shade: .1);
  k.draw(k.oval(_o(70, 284 + pump), 24), body);
  k.limb([_o(232, 350), _o(300, 376), _o(330, 306 - pump)], body, 27);
  k.draw(k.oval(_o(296, 354), 30, 25), body, shade: .1);
  k.draw(k.oval(_o(330, 290 - pump), 24), body);
  // Embout et tête.
  k.draw(k.poly([_o(262, 116), _o(346, 96), _o(346, 256), _o(262, 238)]), Pal.ink, shade: 0);
  k.draw(k.box(const Rect.fromLTWH(332, 88, 26, 176), 10), const Color(0xFF4A4468), shade: 0);
  k.draw(k.oval(_o(184, 176), 126, 120), body);
  for (var i = 0; i < 4; i++) {
    k.stroke([_o(74 + i * 3, 150 + i * 22), _o(96, 150 + i * 22)], color: dark, width: 7);
  }
  // Bandeau.
  k.line(k.blob([_o(72, 128), _o(130, 98), _o(200, 90), _o(294, 124)], closed: false), width: 38);
  k.line(k.blob([_o(72, 128), _o(130, 98), _o(200, 90), _o(294, 124)], closed: false), color: Pal.white, width: 25);
  k.line(k.blob([_o(76, 128), _o(130, 100), _o(200, 92), _o(290, 124)], closed: false), color: Pal.blue, width: 7);
  k.eyes(_o(190, 172), 90, 36, p, lid: const Color(0xFFFF9A6B));
  k.stroke([_o(118, 128), _o(170, 142)], width: 13);
  k.stroke([_o(210, 142), _o(262, 128)], width: 13);
  k.mouth(_o(190, 244), 92, p);
  // Sifflet.
  k.stroke([_o(140, 288), _o(199, 322), _o(252, 286)], color: Pal.blue, width: 6);
  k.draw(k.oval(_o(199, 326), 13), Pal.mustard, width: 5, shade: 0);
  k.sweat(const Rect.fromLTWH(70, 110, 230, 180), p);
}

void _yetina(Ink k, Pose p) {
  const fur = Color(0xFFEAF2FF);
  final sway = math.sin(p.t * 1.2) * 5;
  k.draw(k.spikes(_o(200, 310), 158, 184, 24, ry: .95, turn: p.stress * .1, soft: true), fur, shade: .1);
  k.draw(k.oval(_o(136, 462), 50, 19), const Color(0xFFB7A3F5));
  k.draw(k.oval(_o(264, 462), 50, 19), const Color(0xFFB7A3F5));
  // Bras poilus.
  k.draw(k.blob([_o(74, 270), _o(28, 320), _o(24, 392 + sway), _o(52, 412 + sway), _o(82, 386), _o(104, 330)]), fur, shade: .1);
  k.draw(k.blob([_o(326, 270), _o(372, 300), _o(368, 240 - sway - p.talk * 20), _o(342, 214 - sway - p.talk * 20), _o(314, 236), _o(300, 320)]), fur, shade: .1);
  // Flacon de sérum.
  final h = _o(350, 206 - sway - p.talk * 20);
  k.draw(k.box(Rect.fromCenter(center: h, width: 36, height: 50), 9), const Color(0xFF7FE0D0), width: 6);
  k.draw(k.box(Rect.fromCenter(center: h - const Offset(0, 36), width: 18, height: 20), 5), Pal.ink, shade: 0, width: 4);
  // Tête.
  k.draw(k.spikes(_o(200, 190), 118, 138, 20, soft: true, turn: .12), fur, shade: .1);
  k.draw(k.blob([_o(200, 116), _o(270, 140), _o(284, 204), _o(250, 262), _o(200, 276), _o(150, 262), _o(116, 204), _o(130, 140)]), const Color(0xFFB7A3F5));
  // Masque de soin.
  k.fill(k.blob([_o(200, 132), _o(256, 150), _o(266, 204), _o(238, 250), _o(200, 260), _o(162, 250), _o(134, 204), _o(144, 150)]), const Color(0xFFD6F5DD));
  // Serviette en turban.
  k.draw(k.blob([_o(96, 128), _o(120, 62), _o(200, 34), _o(284, 62), _o(306, 128), _o(200, 98)]), Pal.gum);
  k.draw(k.oval(_o(214, 48), 33, 25), const Color(0xFFFF6FB5));
  k.stroke([_o(140, 98), _o(190, 74)], color: const Color(0xFFE85FA3), width: 6);
  k.eyes(_o(200, 186), 82, 31, p, lid: const Color(0xFFBFEBCB), lashes: true);
  k.dot(_o(200, 214), 8, const Color(0xFF8268D9));
  k.mouth(_o(200, 240), 50, p, lip: const Color(0xFFFF6FB5), lipWidth: 5);
  if (p.cracked) {
    k.draw(k.poly([_o(180, 232), _o(192, 232), _o(186, 256)]), Pal.white, width: 4, shade: 0);
    k.draw(k.poly([_o(208, 232), _o(220, 232), _o(214, 256)]), Pal.white, width: 4, shade: 0);
  }
  k.sweat(const Rect.fromLTWH(90, 130, 220, 180), p);
}

void _carl(Ink k, Pose p) {
  const orange = Color(0xFFFF8A1F);
  final strut = math.sin(p.t * 2.1) * 5;
  // Fanes de rockstar.
  for (var i = 0; i < 7; i++) {
    final a = -math.pi / 2 + (i - 3) * .33 + math.sin(p.t * 2.4 + i) * (.03 + p.stress * .08);
    final len = 96.0 - (i - 3).abs() * 7;
    final d = Offset(math.cos(a), math.sin(a));
    final n = Offset(-d.dy, d.dx);
    final base = _o(200 + (i - 3) * 9, 116);
    k.draw(k.blob([base, base + d * len * .5 + n * 17, base + d * len, base + d * len * .5 - n * 17]), i.isEven ? const Color(0xFF4DBB3A) : const Color(0xFF7AD850), width: 6);
  }
  // Jambes.
  k.limb([_o(184, 420), _o(176, 460)], Pal.ink, 8);
  k.limb([_o(214, 420), _o(224, 460)], Pal.ink, 8);
  k.draw(k.oval(_o(166, 464), 24, 10), Pal.tomato, width: 5);
  k.draw(k.oval(_o(236, 464), 24, 10), Pal.tomato, width: 5);
  // Corps.
  k.draw(k.blob([_o(200, 100), _o(278, 118), _o(296, 178), _o(272, 280), _o(236, 380), _o(200, 440), _o(164, 380), _o(128, 280), _o(104, 178), _o(122, 118)]), orange);
  for (final (a, b) in [(_o(118, 154), _o(142, 158)), (_o(262, 268), _o(240, 272)), (_o(146, 318), _o(172, 322)), (_o(238, 344), _o(220, 348))]) {
    k.stroke([a, b], color: const Color(0xFFD9610A), width: 6);
  }
  // Perfecto.
  k.draw(k.poly([_o(134, 290), _o(196, 340), _o(178, 414), _o(158, 370)]), Pal.ink, shade: 0);
  k.draw(k.poly([_o(266, 290), _o(204, 340), _o(222, 414), _o(242, 370)]), Pal.ink, shade: 0);
  for (final o in [_o(160, 330), _o(172, 362), _o(240, 330), _o(228, 362)]) {
    k.dot(o, 4.5, Pal.mustard);
  }
  k.limb([_o(134, 300), _o(82, 330), _o(98, 372 + strut)], Pal.ink, 15);
  k.limb([_o(266, 300), _o(326, 296), _o(318, 240 - strut - p.talk * 14)], Pal.ink, 15);
  // Micro.
  final m = _o(318, 226 - strut - p.talk * 14);
  k.stroke([m + const Offset(0, 22), m + const Offset(-10, -10)], width: 15);
  k.draw(k.oval(m + const Offset(-14, -24), 18), const Color(0xFFB9C2D0), width: 6);
  // Yeux derrière des lunettes remontées de travers.
  k.eyes(_o(200, 186), 84, 34, p, lid: const Color(0xFFFFB066));
  final g = p.cracked ? math.sin(p.t * 23) * .18 : -.07;
  k.canvas.save();
  k.canvas.translate(200, 146);
  k.canvas.rotate(g);
  k.draw(k.box(const Rect.fromLTWH(-86, -20, 76, 42), 15), Pal.ink, shade: 0);
  k.draw(k.box(const Rect.fromLTWH(10, -20, 76, 42), 15), Pal.ink, shade: 0);
  k.stroke([_o(-14, -6), _o(14, -6)], width: 9);
  k.stroke([_o(-72, -8), _o(-54, 6)], color: const Color(0x99FFFFFF), width: 6);
  k.stroke([_o(26, -8), _o(44, 6)], color: const Color(0x99FFFFFF), width: 6);
  k.canvas.restore();
  k.mouth(_o(200, 252), 70, p);
  k.sweat(const Rect.fromLTWH(110, 130, 180, 200), p);
}

// --- Qui a croqué la Lune ? --------------------------------------------------------

void _solange(Ink k, Pose p) {
  const gold = Color(0xFFFFC21F);
  final flare = p.cracked ? 34.0 : p.stress * 20;
  k.draw(k.spikes(_o(200, 226), 150, 192 + flare, 14, turn: p.t * .22), const Color(0xFFFF7A1A), shade: 0);
  k.draw(k.spikes(_o(200, 226), 140, 166 + flare * .6, 14, turn: -p.t * .16), const Color(0xFFFFA01F), shade: 0, width: 5);
  k.draw(k.oval(_o(200, 226), 142), gold);
  // Boa.
  for (var i = 0; i < 9; i++) {
    final a = math.pi * (.06 + i * .11);
    k.draw(k.spikes(_o(200 + math.cos(a) * 158, 316 + math.sin(a) * 92 + math.sin(p.t * 2 + i) * 3), 25, 35, 9, soft: true, turn: i * .7), i.isEven ? Pal.gum : const Color(0xFFFF6FB5), width: 5, shade: .1);
  }
  k.cheeks(_o(200, 258), 170, 21);
  // Fard et yeux.
  k.fill(k.oval(_o(156, 190), 45, 42), const Color(0xFF9B6BFF));
  k.fill(k.oval(_o(246, 190), 45, 42), const Color(0xFF9B6BFF));
  k.eyes(_o(201, 198), 90, 34, p, lid: const Color(0xFFB993FF), lashes: true);
  k.stroke([_o(116, 134), _o(150, 120), _o(184, 136)], width: 7);
  k.stroke([_o(218, 136), _o(252, 120), _o(286, 134)], width: 7);
  k.mouth(_o(200, 288), 92, p, lip: const Color(0xFFE0183C), lipWidth: 14);
  k.dot(_o(262, 262), 6);
  // Diadème étoile.
  k.draw(k.spikes(_o(200, 82), 19, 42, 5, turn: -math.pi / 2), Pal.white, width: 6, shade: .1);
  k.sweat(const Rect.fromLTWH(80, 140, 240, 170), p);
}

void _zblorg(Ink k, Pose p) {
  const slime = Color(0xFF8BE04E);
  final ooze = math.sin(p.t * 1.8) * 7;
  // Yeux sur tiges, derrière.
  const stalks = [(66.0, 176.0, 21.0), (108.0, 112.0, 23.0), (160.0, 74.0, 19.0), (246.0, 72.0, 21.0), (298.0, 116.0, 24.0), (340.0, 182.0, 20.0)];
  for (var i = 0; i < stalks.length; i++) {
    final (x, y, r) = stalks[i];
    final d = Offset(math.sin(p.t * 1.9 + i * 1.3) * 7, math.cos(p.t * 1.5 + i) * 5);
    k.limb([_o(200 + (x - 200) * .45, 236), _o(200 + (x - 200) * .8, y + 58), _o(x, y + 8) + d], slime, 15);
    k.eye(_o(x, y) + d, r, p, phase: i * 1.7 + 1, lid: const Color(0xFF6BC232));
  }
  // Corps gluant.
  k.draw(
    k.blob([_o(200, 164), _o(290, 200), _o(312, 300), _o(320, 390), _o(368 + ooze, 446), _o(330, 470), _o(262, 456), _o(200, 470), _o(138, 456), _o(70, 470), _o(32 - ooze, 446), _o(80, 390), _o(88, 300), _o(110, 200)]),
    slime,
  );
  // Chemise hawaïenne ouverte.
  k.draw(k.poly([_o(96, 316), _o(166, 330), _o(152, 440), _o(86, 424)]), Pal.tomato, width: 6);
  k.draw(k.poly([_o(304, 316), _o(234, 330), _o(248, 440), _o(314, 424)]), Pal.tomato, width: 6);
  for (final o in [_o(118, 352), _o(134, 402), _o(108, 400), _o(284, 352), _o(268, 402), _o(294, 400)]) {
    k.fill(k.spikes(o, 5, 12, 5, soft: true), Pal.mustard);
  }
  // Appareil photo.
  k.stroke([_o(142, 300), _o(176, 372), _o(200, 382), _o(224, 372), _o(258, 300)], width: 6);
  k.draw(k.box(const Rect.fromLTWH(160, 368, 80, 54), 10), Pal.ink, shade: 0);
  k.draw(k.oval(_o(200, 396), 19), const Color(0xFF8FD8FF), width: 6);
  k.dot(_o(228, 380), 5, Pal.tomato);
  // Bob.
  k.draw(k.blob([_o(136, 186), _o(150, 130), _o(200, 116), _o(250, 130), _o(264, 186)]), Pal.mustard);
  k.draw(k.blob([_o(102, 192), _o(200, 164), _o(298, 192), _o(290, 208), _o(200, 188), _o(110, 208)]), const Color(0xFFFFDB73));
  // Trois yeux de face.
  k.eye(_o(148, 238), 24, p, lid: const Color(0xFF6BC232));
  k.eye(_o(200, 226), 31, p, phase: 2.4, lid: const Color(0xFF6BC232));
  k.eye(_o(252, 238), 24, p, phase: 4, lid: const Color(0xFF6BC232));
  k.mouth(_o(200, 294), 104, p);
  k.sweat(const Rect.fromLTWH(90, 200, 220, 160), p);
}

void _bajoues(Ink k, Pose p) {
  const fur = Color(0xFFE9A755);
  const cream = Color(0xFFFFEBCB);
  final chew = math.sin(p.t * 9) * (p.talk > .05 ? 5 : 2);
  // Oreilles.
  k.draw(k.oval(_o(116, 126), 34), fur);
  k.draw(k.oval(_o(284, 126), 34), fur);
  k.dot(_o(116, 130), 17, Pal.gum);
  k.dot(_o(284, 130), 17, Pal.gum);
  // Veste.
  k.draw(k.blob([_o(200, 290), _o(292, 318), _o(312, 400), _o(290, 462), _o(110, 462), _o(88, 400), _o(108, 318)]), const Color(0xFF6E8242));
  k.stroke([_o(200, 340), _o(200, 456)], width: 6);
  for (var i = 0; i < 3; i++) {
    k.dot(_o(218, 366 + i * 32), 6.5, Pal.mustard);
  }
  for (final (x, c) in [(134.0, Pal.tomato), (162.0, Pal.blue)]) {
    k.draw(k.poly([_o(x - 9, 362), _o(x + 9, 362), _o(x + 9, 382), _o(x - 9, 382)]), c, width: 4, shade: 0);
    k.draw(k.oval(_o(x, 394), 12), Pal.mustard, width: 4, shade: 0);
  }
  k.draw(k.blob([_o(82, 330), _o(110, 312), _o(146, 326), _o(130, 346), _o(92, 352)]), Pal.mustard, width: 5);
  k.draw(k.blob([_o(318, 330), _o(290, 312), _o(254, 326), _o(270, 346), _o(308, 352)]), Pal.mustard, width: 5);
  // Bras : salut militaire.
  k.limb([_o(98, 366), _o(62, 402), _o(96, 436)], const Color(0xFF6E8242), 26);
  k.limb([_o(304, 362), _o(356, 318), _o(312, 200 - p.talk * 8)], const Color(0xFF6E8242), 24);
  k.draw(k.oval(_o(306, 190 - p.talk * 8), 18), cream);
  // Tête et joues énormes.
  k.draw(k.blob([_o(200, 104), _o(276, 132), _o(300, 214), _o(270, 300), _o(200, 320), _o(130, 300), _o(100, 214), _o(124, 132)]), fur);
  k.draw(k.oval(_o(120 - chew, 258), 66 + p.stress * 10, 60), cream);
  k.draw(k.oval(_o(280 + chew, 258), 66 + p.stress * 10, 60), cream);
  k.fill(k.oval(_o(200, 262), 46, 44), cream);
  k.stroke([_o(82 - chew, 242), _o(96 - chew, 226), _o(118 - chew, 220)], color: Pal.white, width: 9);
  k.eyes(_o(200, 186), 82, 31, p, lid: const Color(0xFFC9853A));
  k.dot(_o(200, 226), 11, Pal.tomato);
  k.mouth(_o(200, 262), 50, p);
  if (!p.cracked) {
    k.draw(k.box(const Rect.fromLTWH(188, 250, 12, 17), 3), Pal.white, width: 4, shade: 0);
    k.draw(k.box(const Rect.fromLTWH(201, 250, 12, 17), 3), Pal.white, width: 4, shade: 0);
  }
  // Casquette.
  k.draw(k.blob([_o(110, 128), _o(108, 74), _o(200, 44), _o(292, 74), _o(290, 128)]), const Color(0xFF556733));
  k.draw(k.blob([_o(100, 134), _o(200, 110), _o(300, 134), _o(268, 156), _o(200, 144), _o(132, 156)]), Pal.ink, shade: 0);
  k.draw(k.spikes(_o(200, 88), 9, 21, 5, turn: -math.pi / 2), Pal.mustard, width: 5, shade: 0);
  k.sweat(const Rect.fromLTWH(90, 150, 220, 160), p);
}

// --- Céréales Killer -----------------------------------------------------------------

void _plumeone(Ink k, Pose p) {
  const grey = Color(0xFF8D9FB5);
  const dark = Color(0xFF2B2547);
  final bob = math.sin(p.t * 1.5) * 5 + p.talk * 6;
  // Pattes.
  for (final x in [168.0, 232.0]) {
    k.stroke([_o(x, 420), _o(x, 462)], width: 17);
    k.stroke([_o(x, 420), _o(x, 462)], color: Pal.tomato, width: 8);
    k.stroke([_o(x - 24, 468), _o(x, 460), _o(x + 24, 468)], width: 13);
    k.stroke([_o(x - 22, 467), _o(x, 460), _o(x + 22, 467)], color: Pal.tomato, width: 6);
  }
  // Queue, corps en costume rayé.
  k.draw(k.poly([_o(300, 370), _o(378, 402), _o(372, 440), _o(280, 424)]), grey);
  k.draw(k.blob([_o(200, 236), _o(296, 268), _o(328, 350), _o(280, 428), _o(200, 440), _o(120, 428), _o(72, 350), _o(104, 268)]), dark, shade: 0);
  for (var i = 0; i < 7; i++) {
    k.stroke([_o(106 + i * 32, 296 - (3 - (i - 3).abs()) * 6), _o(108 + i * 31, 414)], color: const Color(0xFF6A5FA0), width: 4);
  }
  k.draw(k.poly([_o(160, 256), _o(240, 256), _o(200, 356)]), Pal.white, shade: .08);
  k.draw(k.poly([_o(192, 282), _o(208, 282), _o(218, 344), _o(200, 366), _o(182, 344)]), Pal.tomato, width: 5);
  k.draw(k.blob([_o(92, 282), _o(56, 340), _o(66, 402), _o(122, 392), _o(134, 320)]), grey);
  k.draw(k.blob([_o(308, 282), _o(344, 330), _o(330, 396), _o(276, 392), _o(266, 320)]), grey);
  // Cou irisé, tête.
  k.draw(k.blob([_o(146, 200 + bob), _o(254, 200 + bob), _o(268, 262), _o(200, 288), _o(132, 262)]), const Color(0xFF3FB58E));
  k.stroke([_o(146, 252), _o(200, 272), _o(254, 252)], color: const Color(0xFFB56CFF), width: 11);
  k.draw(k.oval(_o(200, 168 + bob), 80, 74), grey);
  k.eyes(_o(200, 156 + bob), 92, 32, p, lid: const Color(0xFF6D8299));
  // Bec : il s'ouvre pour parler.
  final open = p.cracked ? 26 + math.sin(p.t * 18) * 10 : p.talk * 30;
  k.draw(k.blob([_o(176, 200 + bob + open * .4), _o(224, 200 + bob + open * .4), _o(200, 232 + bob + open)]), const Color(0xFFE08A1E), width: 6);
  k.draw(k.blob([_o(166, 196 + bob), _o(200, 180 + bob), _o(234, 196 + bob), _o(200, 230 + bob)]), Pal.mustard, width: 6);
  k.draw(k.oval(_o(200, 184 + bob), 19, 10), Pal.white, width: 5, shade: 0);
  // Gressin en guise de cigare.
  k.limb([_o(222, 212 + bob + open * .3), _o(296, 230 + bob + open * .3)], const Color(0xFFE8B66B), 11);
  // Borsalino.
  k.draw(k.blob([_o(132, 104 + bob), _o(140, 44 + bob), _o(180, 34 + bob), _o(200, 46 + bob), _o(222, 34 + bob), _o(262, 46 + bob), _o(268, 104 + bob)]), dark, shade: 0);
  k.line(k.blob([_o(136, 92 + bob), _o(200, 84 + bob), _o(264, 92 + bob)], closed: false), color: Pal.tomato, width: 17);
  k.draw(k.blob([_o(88, 108 + bob), _o(200, 92 + bob), _o(312, 108 + bob), _o(296, 124 + bob), _o(200, 114 + bob), _o(104, 124 + bob)]), dark, shade: 0);
  k.sweat(Rect.fromLTWH(110, 120 + bob, 180, 160), p);
}

void _mamie(Ink k, Pose p) {
  const skin = Color(0xFFFFCFA6);
  const hair = Color(0xFFD9D4EA);
  final rock = math.sin(p.t * 2) * 4;
  // Chaise gaming.
  k.draw(k.blob([_o(200, 96), _o(306, 118), _o(330, 260), _o(326, 440), _o(74, 440), _o(70, 260), _o(94, 118)]), const Color(0xFF2B2547), shade: 0);
  k.stroke([_o(94, 160), _o(90, 400)], color: Pal.tomato, width: 13);
  k.stroke([_o(306, 160), _o(310, 400)], color: Pal.tomato, width: 13);
  // Corps, châle au crochet.
  k.draw(k.blob([_o(200, 290), _o(290, 316), _o(318, 400), _o(306, 466), _o(94, 466), _o(82, 400), _o(110, 316)]), const Color(0xFF9B6BFF));
  k.draw(k.poly([_o(100, 326), _o(200, 296), _o(300, 326), _o(272, 380), _o(236, 356), _o(200, 402), _o(164, 356), _o(128, 380)]), Pal.gum);
  // Mains et manette.
  k.draw(k.box(Rect.fromLTWH(136, 408 + rock * .5, 128, 48), 24), Pal.ink, shade: 0);
  k.dot(_o(166, 430 + rock * .5), 9, Pal.white);
  k.dot(_o(236, 424 + rock * .5), 6, Pal.tomato);
  k.dot(_o(222, 436 + rock * .5), 6, Pal.mint);
  k.draw(k.oval(_o(134, 432 + rock), 23), skin);
  k.draw(k.oval(_o(266, 432 - rock), 23), skin);
  // Chignon, cheveux, visage.
  k.draw(k.oval(_o(200, 58), 43, 38), hair);
  k.stroke([_o(180, 50), _o(204, 40), _o(222, 58), _o(200, 72)], color: const Color(0xFFA89FC9), width: 5);
  k.draw(k.spikes(_o(200, 176), 104, 122, 14, soft: true), hair);
  k.draw(k.blob([_o(200, 98), _o(272, 130), _o(286, 204), _o(252, 278), _o(200, 298), _o(148, 278), _o(114, 204), _o(128, 130)]), skin);
  k.stroke([_o(166, 118), _o(200, 112), _o(234, 118)], color: const Color(0xFFD99A6C), width: 5);
  k.cheeks(_o(200, 236), 136, 19);
  // Lunettes loupe.
  k.eyes(_o(200, 190), 98, 39, p, lid: const Color(0xFFF0B488));
  k.line(k.oval(_o(151, 190), 48), color: Pal.mustard, width: 9);
  k.line(k.oval(_o(249, 190), 48), color: Pal.mustard, width: 9);
  k.stroke([_o(196, 186), _o(204, 186)], color: Pal.mustard, width: 9);
  k.stroke([_o(118, 134), _o(166, 126)], color: hair, width: 13);
  k.stroke([_o(234, 126), _o(282, 134)], color: hair, width: 13);
  k.dot(_o(200, 226), 9, const Color(0xFFF0A070));
  k.mouth(_o(200, 262), 64, p, lip: const Color(0xFFD8406C), lipWidth: 5);
  // Casque RGB.
  final hue = HSVColorLite.rainbow(p.t * .35);
  k.line(k.blob([_o(92, 188), _o(104, 100), _o(200, 62), _o(296, 100), _o(308, 188)], closed: false), width: 27);
  k.line(k.blob([_o(92, 188), _o(104, 100), _o(200, 62), _o(296, 100), _o(308, 188)], closed: false), color: hue, width: 11);
  k.draw(k.box(const Rect.fromLTWH(66, 162, 42, 80), 17), hue);
  k.draw(k.box(const Rect.fromLTWH(292, 162, 42, 80), 17), hue);
  k.stroke([_o(88, 240), _o(98, 286), _o(142, 288)], width: 8);
  k.draw(k.oval(_o(148, 288), 11), Pal.ink, shade: 0);
  k.sweat(const Rect.fromLTWH(100, 130, 200, 170), p);
}

void _fredo(Ink k, Pose p) {
  const shell = Color(0xFF4FD3CB);
  const dark = Color(0xFF2A9C96);
  // La lumière s'allume quand il ment, donc dès qu'il stresse.
  final lit = p.cracked || p.stress > .3 || p.talk > .3;
  final open = p.cracked ? 46 + math.sin(p.t * 20) * 16 : p.talk * 44;
  // Roulettes.
  for (final x in [122.0, 278.0]) {
    k.draw(k.oval(_o(x, 458), 14), Pal.ink, shade: 0);
  }
  // Bras.
  k.limb([_o(94, 300), _o(44, 330), _o(36, 280 - p.talk * 20)], dark, 14);
  k.limb([_o(306, 300), _o(352, 338), _o(366, 296 + p.talk * 16)], dark, 14);
  k.draw(k.oval(_o(36, 270 - p.talk * 20), 18), shell);
  k.draw(k.oval(_o(366, 288 + p.talk * 16), 18), shell);
  // Caisse du bas.
  k.draw(k.box(const Rect.fromLTWH(92, 214, 216, 238), 26), shell);
  // L'intérieur éclairé sert de bouche.
  if (open > 3) {
    final inside = Rect.fromLTWH(104, 214 - open * .2, 192, open + 10);
    k.draw(k.box(inside, 9), lit ? const Color(0xFFFFF3A6) : const Color(0xFF3A3560), shade: 0);
    if (open > 18) {
      k.draw(k.box(Rect.fromLTWH(124, inside.bottom - 26, 24, 25), 4), Pal.white, width: 4, shade: 0);
      k.draw(k.oval(_o(182, inside.bottom - 13), 13), Pal.tomato, width: 4, shade: 0);
      k.draw(k.oval(_o(214, inside.bottom - 12), 11), const Color(0xFF6CC644), width: 4, shade: 0);
      k.draw(k.poly([_o(240, inside.bottom - 3), _o(278, inside.bottom - 3), _o(240, inside.bottom - 23)]), Pal.mustard, width: 4, shade: 0);
    }
  }
  // Porte du haut : la tête.
  k.canvas.save();
  k.canvas.translate(92, 214 - open * .45);
  k.canvas.rotate(-open * .0022);
  k.canvas.translate(-92, -214);
  k.draw(k.box(const Rect.fromLTWH(92, 50, 216, 164), 28), shell);
  k.stroke([_o(116, 82), _o(116, 140)], color: Pal.white, width: 10);
  k.eyes(_o(202, 122), 88, 37, p, lid: dark);
  k.stroke([_o(140, 72), _o(176, 66)], width: 9);
  k.stroke([_o(228, 62), _o(264, 74)], width: 9);
  if (open <= 3) k.mouth(_o(202, 188), 74, p);
  k.draw(k.box(const Rect.fromLTWH(292, 146, 15, 48), 7), Pal.paper, width: 5, shade: 0);
  k.canvas.restore();
  k.draw(k.box(const Rect.fromLTWH(292, 262, 15, 76), 7), Pal.paper, width: 5, shade: 0);
  // Aimants.
  k.draw(k.spikes(_o(142, 292), 10, 23, 5, turn: -.3), Pal.mustard, width: 5, shade: 0);
  k.draw(k.oval(_o(196, 340), 18), Pal.tomato, width: 5, shade: 0);
  k.draw(k.poly([_o(134, 372), _o(176, 366), _o(182, 412), _o(140, 418)]), Pal.white, width: 5, shade: 0);
  k.stroke([_o(146, 386), _o(168, 383)], width: 4);
  k.stroke([_o(149, 400), _o(171, 397)], width: 4);
  if (lit) {
    k.canvas.drawCircle(_o(200, 226), 190, Paint()..shader = Gradient.radial(_o(200, 226), 190, const [Color(0x55FFF3A6), Color(0x00FFF3A6)]));
  }
  k.sweat(const Rect.fromLTWH(80, 90, 240, 260), p);
}

/// Petite conversion teinte → couleur, sans dépendre de la couche widgets.
abstract final class HSVColorLite {
  static Color rainbow(double h) {
    double f(double n) {
      final x = (n + h * 6) % 6;
      return (x < 1 ? x : x < 3 ? 1 : x < 4 ? 4 - x : 0).toDouble();
    }
    return Color.fromRGBO((90 + 165 * f(2)).round(), (90 + 165 * f(0)).round(), (90 + 165 * f(4)).round(), 1);
  }
}
