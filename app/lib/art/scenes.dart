import 'dart:math' as math;
import 'dart:ui';

import 'ink.dart';

/// Les scènes de crime sont peintes dans un décor virtuel de 1600 × 1000.
const sceneSize = Size(1600, 1000);

class SceneArt {
  const SceneArt({required this.color, required this.spots, required this.paint});

  /// Couleur dominante de l'affaire.
  final Color color;

  /// Zone cliquable de chaque indice.
  final Map<String, Rect> spots;
  final void Function(Ink k, Pose p) paint;
}

final scenes = <String, SceneArt>{
  'pop': const SceneArt(
    color: Color(0xFFFF6FB5),
    spots: {
      'balloon': Rect.fromLTWH(560, 690, 440, 230),
      'cake': Rect.fromLTWH(70, 330, 330, 520),
      'turntable': Rect.fromLTWH(1130, 420, 410, 330),
      'photo': Rect.fromLTWH(450, 230, 260, 420),
      'bouquet': Rect.fromLTWH(1090, 780, 270, 190),
      'guestbook': Rect.fromLTWH(830, 380, 200, 290),
    },
    paint: _pop,
  ),
  'sauna': const SceneArt(
    color: Color(0xFF38B6C9),
    spots: {
      'bucket': Rect.fromLTWH(640, 600, 270, 300),
      'thermostat': Rect.fromLTWH(1090, 190, 190, 220),
      'towels': Rect.fromLTWH(400, 420, 230, 230),
      'locker': Rect.fromLTWH(90, 210, 240, 520),
      'register': Rect.fromLTWH(1230, 480, 290, 360),
      'hat': Rect.fromLTWH(960, 780, 250, 180),
    },
    paint: _sauna,
  ),
  'moon': const SceneArt(
    color: Color(0xFF8C6BFF),
    spots: {
      'bite': Rect.fromLTWH(560, 470, 460, 300),
      'crumbs': Rect.fromLTWH(800, 800, 330, 160),
      'flag': Rect.fromLTWH(330, 270, 230, 370),
      'telescope': Rect.fromLTWH(60, 480, 280, 370),
      'reviews': Rect.fromLTWH(420, 720, 250, 230),
      'rover': Rect.fromLTWH(1130, 500, 420, 300),
    },
    paint: _moon,
  ),
  'cereal': const SceneArt(
    color: Color(0xFFFFB52E),
    spots: {
      'bowl': Rect.fromLTWH(530, 480, 520, 390),
      'phone': Rect.fromLTWH(320, 440, 200, 460),
      'milk': Rect.fromLTWH(1080, 330, 210, 330),
      'window': Rect.fromLTWH(560, 110, 330, 310),
      'keyboard': Rect.fromLTWH(1170, 700, 370, 230),
      'magnets': Rect.fromLTWH(60, 200, 260, 330),
    },
    paint: _cereal,
  ),
};

/// Peint la scène pour qu'elle couvre exactement [rect] (même rapport largeur/hauteur).
void paintScene(Canvas canvas, Rect rect, String id, double t, {Offset look = Offset.zero, bool still = false}) {
  canvas.save();
  canvas.clipRect(rect);
  canvas.translate(rect.left, rect.top);
  canvas.scale(rect.width / sceneSize.width, rect.height / sceneSize.height);
  scenes[id]!.paint(Ink(canvas, t: t, w: 7, wob: 1.6, still: still), Pose(t: t, look: look));
  canvas.restore();
}

Offset _o(double x, double y) => Offset(x, y);
Rect _r(double x, double y, double w, double h) => Rect.fromLTWH(x, y, w, h);

void _flat(Ink k, Rect r, Color c) => k.canvas.drawRect(r, Paint()..color = c);

void _shadow(Ink k, Offset c, double w, [double h = 34]) =>
    k.canvas.drawOval(Rect.fromCenter(center: c, width: w, height: h), Paint()..color = const Color(0x3317132B));

/// Ruban « police » qui traverse le bas du décor.
void _tape(Ink k, Offset a, Offset b) {
  final d = (b - a) / (b - a).distance;
  final n = Offset(-d.dy, d.dx) * 21;
  final band = k.poly([a - n, b - n, b + n, a + n]);
  k.fill(band, Pal.mustard);
  k.canvas.save();
  k.canvas.clipPath(band);
  final len = (b - a).distance;
  for (var x = 0.0; x < len; x += 92) {
    final p = a + d * x;
    k.fill(Path()..addPolygon([p - n, p - n + d * 38, p + n + d * 18, p + n - d * 20], true), Pal.ink);
  }
  k.canvas.restore();
  k.line(band, width: 6);
}

// --- Salle des fêtes -----------------------------------------------------------------

void _pop(Ink k, Pose p) {
  _flat(k, _r(0, 0, 1600, 660), const Color(0xFFFF9CCB));
  for (var i = 0; i < 9; i++) {
    _flat(k, _r(i * 180.0, 0, 90, 660), const Color(0xFFFF8CC1));
  }
  // Parquet en damier vu en perspective.
  _flat(k, _r(0, 640, 1600, 360), const Color(0xFF7C4DFF));
  for (var row = 0; row < 4; row++) {
    double y(int r) => 640 + 360 * math.pow(r / 4, 1.35).toDouble();
    for (var c = -9; c < 9; c++) {
      if ((c + row).isOdd) continue;
      double x(int cc, int r) => 800 + cc * (110 + 62.0 * math.pow(r / 4, 1.2));
      k.fill(Path()..addPolygon([_o(x(c, row), y(row)), _o(x(c + 1, row), y(row)), _o(x(c + 1, row + 1), y(row + 1)), _o(x(c, row + 1), y(row + 1))], true), const Color(0xFF9A74FF));
    }
  }
  k.stroke([_o(-10, 640), _o(800, 642), _o(1610, 640)]);
  // Rideaux.
  for (final s in [1.0, -1.0]) {
    final x = s > 0 ? 0.0 : 1600.0;
    k.draw(k.blob([_o(x - 40 * s, -40), _o(x + 250 * s, -40), _o(x + 200 * s, 150), _o(x + 70 * s, 330), _o(x + 90 * s, 700), _o(x - 40 * s, 700)]), const Color(0xFFD62E6E));
    k.stroke([_o(x + 120 * s, 0), _o(x + 90 * s, 160), _o(x + 30 * s, 320)], color: const Color(0xFFA81C52), width: 8);
    k.draw(k.box(Rect.fromCenter(center: _o(x + 45 * s, 326), width: 130, height: 34), 14), Pal.mustard);
  }
  // Fanions.
  k.stroke([_o(200, 40), _o(500, 130), _o(800, 90), _o(1100, 130), _o(1400, 40)], width: 5);
  const flags = [Pal.mustard, Pal.mint, Pal.white, Pal.tomato, Pal.blue];
  for (var i = 0; i < 12; i++) {
    final x = 255.0 + i * 98;
    final u = (x - 200) / 1200;
    final y = 58 + 74 * math.sin(u * math.pi * 2 - math.pi / 2).abs().clamp(0, 1) * .3 + 60 * math.sin(u * math.pi).clamp(0, 1);
    k.draw(k.poly([_o(x - 27, y - 8), _o(x + 27, y - 8), _o(x + math.sin(p.t * 2 + i) * 5, y + 50)]), flags[i % 5], width: 5, shade: 0);
  }
  // Boule à facettes.
  k.stroke([_o(790, -10), _o(790, 130)], width: 5);
  k.draw(k.oval(_o(790, 188), 62), const Color(0xFFD8E4FF));
  for (var i = -2; i <= 2; i++) {
    k.stroke([_o(730, 188 + i * 22), _o(790, 194 + i * 24), _o(850, 188 + i * 22)], color: const Color(0xFF9FB0D8), width: 4);
  }
  k.eyes(_o(790, 184), 46, 19, p);
  for (var i = 0; i < 9; i++) {
    final a = p.t * .25 + i * .7;
    k.dot(_o(800 + math.cos(a) * 640, 360 + math.sin(a * 1.3) * 190), 13, const Color(0x55FFFFFF));
  }

  // Photomaton.
  _shadow(k, _o(585, 650), 290);
  k.draw(k.box(_r(462, 246, 240, 400), 20), Pal.mint);
  k.draw(k.box(_r(486, 316, 134, 300), 8), Pal.ink, shade: 0);
  k.draw(k.blob([_o(488, 318), _o(560, 318), _o(576, 450), _o(560, 612), _o(488, 612)]), Pal.tomato);
  k.stroke([_o(520, 330), _o(526, 600)], color: const Color(0xFFC22C1B), width: 6);
  k.draw(k.box(_r(476, 262, 212, 42), 12), Pal.mustard, shade: 0);
  k.eyes(_o(582, 283), 54, 19, p);
  k.draw(k.box(_r(634, 340, 50, 130), 6), Pal.white, width: 5, shade: 0);
  for (var i = 0; i < 3; i++) {
    k.fill(k.box(_r(641, 350 + i * 40.0, 36, 32), 3), [Pal.gum, Pal.blue, Pal.ink][i]);
  }

  // Pupitre et livre d'or.
  _shadow(k, _o(930, 662), 210);
  k.draw(k.poly([_o(905, 500), _o(955, 500), _o(968, 655), _o(892, 655)]), const Color(0xFFB8743A));
  k.draw(k.poly([_o(842, 440), _o(1018, 440), _o(1000, 512), _o(860, 512)]), const Color(0xFFD28A4A));
  k.draw(k.blob([_o(930, 420), _o(884, 396), _o(838, 406), _o(842, 468), _o(886, 462), _o(930, 482)]), Pal.white, shade: .06);
  k.draw(k.blob([_o(930, 420), _o(976, 396), _o(1022, 406), _o(1018, 468), _o(974, 462), _o(930, 482)]), Pal.white, shade: .06);
  k.eyes(_o(930, 434), 88, 17, p);
  for (var i = 0; i < 2; i++) {
    k.stroke([_o(862, 456 + i * 9), _o(900, 454 + i * 9)], width: 3, color: const Color(0xFF9A8FB8));
    k.stroke([_o(960, 454 + i * 9), _o(998, 456 + i * 9)], width: 3, color: const Color(0xFF9A8FB8));
  }

  // Platines.
  _shadow(k, _o(1335, 752), 440);
  k.draw(k.box(_r(1140, 540, 390, 206), 20), const Color(0xFF2B2150), shade: 0);
  for (var i = 0; i < 6; i++) {
    final h = 26 + 74 * noise(i, (p.t * 6).floor());
    k.fill(Path()..addRect(_r(1172.0 + i * 58, 724 - h, 38, h)), [Pal.mint, Pal.mustard, Pal.gum][i % 3]);
  }
  k.draw(k.box(_r(1126, 494, 418, 62), 14), const Color(0xFFE8E2FF));
  for (final x in [1220.0, 1450.0]) {
    k.draw(k.oval(_o(x, 484), 82, 27), Pal.ink, shade: 0);
    k.draw(k.oval(_o(x, 482), 25, 9), x < 1300 ? Pal.tomato : Pal.mint, width: 4, shade: 0);
  }
  k.eyes(_o(1335, 446), 66, 29, p);
  k.draw(k.blob([_o(1292, 486), _o(1312, 474), _o(1358, 474), _o(1378, 486), _o(1335, 500)]), Pal.mustard, width: 5, shade: 0);

  // Pièce montée.
  _shadow(k, _o(235, 852), 370, 44);
  k.draw(k.blob([_o(84, 690), _o(386, 690), _o(366, 850), _o(104, 850)]), Pal.white, shade: .1);
  k.stroke([_o(150, 706), _o(144, 838)], color: const Color(0xFFD9D0F0), width: 7);
  k.stroke([_o(320, 706), _o(328, 838)], color: const Color(0xFFD9D0F0), width: 7);
  const tiers = [(268.0, 600.0, 92.0), (204.0, 516.0, 86.0), (142.0, 436.0, 82.0)];
  for (final (w, y, h) in tiers) {
    k.draw(k.box(Rect.fromLTWH(235 - w / 2, y, w, h), 16), const Color(0xFFFFE3F0));
    k.draw(k.blob([
      _o(235 - w / 2 - 5, y + 2), _o(235, y - 12), _o(235 + w / 2 + 5, y + 2),
      for (var i = 4; i >= 0; i--) _o(235 - w / 2 + w * i / 4, y + (i.isEven ? 34 : 17)),
    ]), Pal.gum, width: 6, shade: 0);
  }
  k.eyes(_o(235, 566), 88, 27, p);
  k.stroke([_o(214, 596), _o(235, 603), _o(256, 596)], width: 6);
  k.draw(k.spikes(_o(212, 404), 17, 28, 9), const Color(0xFF3DBE6C), width: 5, shade: 0);
  k.draw(k.oval(_o(262, 398), 23, 27), Pal.tomato, width: 5);
  k.stroke([_o(262, 426), _o(260, 440)], width: 4);

  // Le marié, ce qu'il en reste.
  final chalk = k.blob([_o(570, 830), _o(620, 730), _o(780, 700), _o(940, 730), _o(992, 820), _o(900, 902), _o(780, 916), _o(650, 896)]);
  k.line(chalk, color: Pal.white, width: 9);
  k.draw(k.blob([_o(650, 810), _o(690, 760), _o(740, 790), _o(790, 744), _o(846, 786), _o(910, 770), _o(920, 832), _o(862, 838), _o(836, 880), _o(780, 846), _o(716, 876), _o(702, 832)]), Pal.tomato);
  k.stroke([_o(914, 806), _o(950, 836), _o(934, 868), _o(976, 886)], width: 6);
  k.eye(_o(742, 806), 27, Pose(t: p.t, cracked: true));
  k.eye(_o(822, 812), 32, Pose(t: p.t, cracked: true), phase: 3);
  k.draw(k.poly([_o(778, 862), _o(740, 840), _o(740, 886)]), Pal.ink, width: 4, shade: 0);
  k.draw(k.poly([_o(778, 862), _o(816, 840), _o(816, 886)]), Pal.ink, width: 4, shade: 0);
  for (final (x, y, a) in [(600.0, 776.0, .3), (962.0, 760.0, 1.2), (690.0, 710.0, 2.0), (888.0, 890.0, .8)]) {
    k.draw(k.poly([_o(x, y), _o(x + 26 * math.cos(a), y + 26 * math.sin(a)), _o(x - 12 * math.sin(a), y + 18 * math.cos(a))]), Pal.tomato, width: 5, shade: 0);
  }

  // Bouquet.
  _shadow(k, _o(1224, 950), 250);
  k.draw(k.poly([_o(1110, 940), _o(1212, 862), _o(1240, 912)]), Pal.white, shade: .1);
  for (var i = 0; i < 6; i++) {
    final c = _o(1236 + (i % 3) * 44, 838 + (i ~/ 3) * 54 + (i.isOdd ? 14 : 0));
    k.draw(k.spikes(c, 19, 34, 6, soft: true, turn: i * .5), [Pal.gum, Pal.mustard, Pal.white][i % 3], width: 5, shade: 0);
  }
  k.eye(_o(1258, 862), 17, p);
  k.eye(_o(1302, 868), 17, p, phase: 4);

  _tape(k, _o(-40, 975), _o(500, 935));
  _tape(k, _o(1640, 860), _o(1420, 1010));
}

// --- Spa -----------------------------------------------------------------------------

void _sauna(Ink k, Pose p) {
  _flat(k, _r(0, 0, 1600, 700), const Color(0xFFE9A55E));
  for (var i = 0; i < 10; i++) {
    _flat(k, _r(0, i * 70.0, 1600, 35), const Color(0xFFDF9850));
    k.stroke([_o(-10, i * 70.0), _o(800, i * 70.0 + 3), _o(1610, i * 70.0)], color: const Color(0xFFB87535), width: 4);
  }
  // Carrelage.
  _flat(k, _r(0, 690, 1600, 310), const Color(0xFF6FD6DE));
  for (var i = 0; i < 4; i++) {
    final y = 690 + 310 * math.pow(i / 4, 1.3).toDouble();
    k.stroke([_o(-10, y), _o(1610, y)], color: const Color(0xFF3FAFBC), width: 4);
  }
  for (var i = -10; i <= 10; i++) {
    k.stroke([_o(800 + i * 96, 690), _o(800 + i * 170, 1010)], color: const Color(0xFF3FAFBC), width: 4);
  }
  k.stroke([_o(-10, 690), _o(800, 692), _o(1610, 690)]);
  // Hublot embué.
  k.draw(k.oval(_o(800, 236), 128), const Color(0xFFB8743A));
  k.draw(k.oval(_o(800, 236), 96), const Color(0xFFBDF1F2), shade: .1);
  k.eyes(_o(800, 226), 74, 25, p);
  k.stroke([_o(772, 276), _o(800, 288), _o(828, 276)], width: 6);
  // Panneau.
  k.draw(k.box(_r(404, 96, 220, 82), 12), Pal.white);
  k.stroke([_o(430, 124), _o(596, 122)], width: 7);
  k.stroke([_o(430, 150), _o(546, 148)], width: 7, color: Pal.tomato);
  // Banc.
  k.draw(k.box(_r(352, 632, 330, 42), 10), const Color(0xFFC57F3E));
  k.draw(k.box(_r(382, 670, 36, 92), 6), const Color(0xFFA8662C));
  k.draw(k.box(_r(612, 670, 36, 92), 6), const Color(0xFFA8662C));

  // Casiers.
  _shadow(k, _o(210, 736), 320, 40);
  k.draw(k.box(_r(60, 220, 60, 510), 10), const Color(0xFF2C7F9E));
  k.draw(k.box(_r(110, 214, 210, 516), 14), const Color(0xFF3F9FC4));
  for (var i = 0; i < 3; i++) {
    k.stroke([_o(150, 252 + i * 22), _o(280, 252 + i * 22)], width: 7);
  }
  k.eyes(_o(215, 372), 84, 32, p);
  k.stroke([_o(180, 424), _o(215, 416), _o(250, 424)]);
  k.draw(k.oval(_o(215, 510), 45), Pal.white, shade: .05);
  k.stroke([_o(196, 490), _o(234, 490), _o(210, 536)], width: 10, color: Pal.tomato);
  k.draw(k.box(_r(282, 556, 22, 54), 8), Pal.mustard, width: 5);

  // Serviettes.
  for (var i = 0; i < 4; i++) {
    k.draw(k.box(_r(420.0 + (i.isOdd ? 8 : -4), 586 - i * 44.0, 196, 50), 22), [Pal.white, Pal.gum, Pal.mint, Pal.white][i], shade: .12);
  }
  k.eyes(_o(520, 518), 66, 21, p);

  // Thermostat.
  k.draw(k.box(_r(1104, 206, 166, 190), 24), const Color(0xFFF4EEFF));
  k.draw(k.oval(_o(1187, 286), 60), Pal.white, shade: .06);
  for (var i = 0; i < 9; i++) {
    final a = math.pi * (.8 + i * .175);
    k.stroke([_o(1187 + math.cos(a) * 45, 286 + math.sin(a) * 45), _o(1187 + math.cos(a) * 55, 286 + math.sin(a) * 55)], width: 5, color: i > 5 ? Pal.tomato : Pal.ink);
  }
  final needle = math.pi * 2.1 + math.sin(p.t * 9) * .06;
  k.eyes(_o(1187, 282), 48, 17, p);
  k.stroke([_o(1187, 306), _o(1187 + math.cos(needle) * 42, 300 + math.sin(needle) * 42)], width: 8, color: Pal.tomato);
  k.draw(k.box(_r(1144, 358, 86, 24), 8), Pal.ink, shade: 0);
  k.dot(_o(1164, 370), 6, Pal.tomato);
  k.dot(_o(1187, 370), 6, Pal.mustard);

  // Registre sur le comptoir.
  _shadow(k, _o(1380, 842), 360, 40);
  k.draw(k.box(_r(1244, 610, 276, 226), 16), const Color(0xFFB8743A));
  k.stroke([_o(1300, 630), _o(1300, 820)], color: const Color(0xFF8E5423), width: 6);
  k.stroke([_o(1462, 630), _o(1462, 820)], color: const Color(0xFF8E5423), width: 6);
  k.draw(k.box(_r(1222, 580, 320, 44), 12), const Color(0xFFD28A4A));
  k.draw(k.poly([_o(1290, 586), _o(1306, 494), _o(1476, 494), _o(1460, 586)]), Pal.tomato);
  k.draw(k.poly([_o(1306, 578), _o(1320, 504), _o(1462, 504), _o(1446, 578)]), Pal.white, width: 5, shade: 0);
  k.eyes(_o(1384, 534), 58, 19, p);
  k.stroke([_o(1340, 566), _o(1424, 566)], width: 4);

  // Bernard, dans son seau.
  _shadow(k, _o(775, 896), 330, 48);
  k.fill(k.blob([_o(560, 900), _o(700, 878), _o(880, 880), _o(990, 912), _o(880, 948), _o(680, 946)]), const Color(0x99E9FBFF));
  k.draw(k.poly([_o(662, 690), _o(888, 690), _o(862, 892), _o(688, 892)]), const Color(0xFFB4BFD6));
  k.stroke([_o(676, 756), _o(876, 756)], color: const Color(0xFF7E8CAB), width: 8);
  k.draw(k.oval(_o(775, 690), 118, 31), const Color(0xFF8AE3F5), shade: 0);
  final bob = math.sin(p.t * 1.8) * 5;
  k.draw(k.blob([_o(700, 692 + bob), _o(716, 636 + bob), _o(775, 612 + bob), _o(834, 636 + bob), _o(850, 692 + bob), _o(775, 706 + bob)]), Pal.white, shade: .1);
  k.eyes(_o(775, 654 + bob), 62, 24, Pose(t: p.t, mood: Mood.sad, look: p.look));
  for (var i = 0; i < 4; i++) {
    k.dot(_o(748 + i * 18, 688 + bob - (i == 0 || i == 3 ? 5 : 0)), 5);
  }
  k.stroke([_o(664, 700), _o(640, 780), _o(690, 830)], width: 6);

  // Chapeau.
  _shadow(k, _o(1085, 940), 260);
  k.draw(k.oval(_o(1085, 916), 116, 31), Pal.ink, shade: 0);
  k.draw(k.blob([_o(1014, 912), _o(1006, 812), _o(1085, 796), _o(1166, 812), _o(1156, 912), _o(1085, 926)]), const Color(0xFF332B5C));
  k.line(k.blob([_o(1014, 890), _o(1085, 904), _o(1156, 890)], closed: false), color: Pal.tomato, width: 21);
  k.eyes(_o(1086, 848), 60, 21, p);

  // Vapeur.
  for (var i = 0; i < 6; i++) {
    final life = (p.t * .1 + i / 6) % 1;
    k.canvas.drawCircle(_o(180 + i * 260 + math.sin(p.t * .7 + i) * 40, 760 - life * 700), 70 + life * 90, Paint()..color = Pal.white.withValues(alpha: .2 * math.sin(life * math.pi)));
  }
  _tape(k, _o(-40, 940), _o(420, 1010));
  _tape(k, _o(1240, 1012), _o(1640, 930));
}

// --- Lune ----------------------------------------------------------------------------

void _moon(Ink k, Pose p) {
  _flat(k, _r(0, 0, 1600, 1000), const Color(0xFF1C1547));
  for (final (c, r, tint) in [(_o(1250, 260), 700.0, const Color(0x883D6BFF)), (_o(260, 200), 560.0, const Color(0x77B56CFF))]) {
    k.canvas.drawCircle(c, r, Paint()..shader = Gradient.radial(c, r, [tint, tint.withValues(alpha: 0)]));
  }
  for (var i = 0; i < 70; i++) {
    final tw = .4 + .6 * noise(i, (p.t * 1.5 + i).floor());
    k.canvas.drawCircle(_o(noise(i, 1) * 1600, noise(i, 2) * 640), 2 + noise(i, 3) * 4, Paint()..color = Pal.cream.withValues(alpha: tw));
  }
  // La Terre, témoin.
  k.draw(k.oval(_o(1290, 210), 132), const Color(0xFF3F9FF0));
  k.canvas.save();
  k.canvas.clipPath(Path()..addOval(Rect.fromCircle(center: _o(1290, 210), radius: 128)));
  k.fill(k.blob([_o(1170, 130), _o(1260, 96), _o(1290, 150), _o(1230, 196), _o(1190, 190)]), Pal.mint);
  k.fill(k.blob([_o(1330, 250), _o(1410, 220), _o(1420, 300), _o(1350, 330)]), Pal.mint);
  k.fill(k.blob([_o(1220, 280), _o(1270, 270), _o(1280, 320), _o(1230, 330)]), Pal.mint);
  k.canvas.restore();
  k.eyes(_o(1290, 196), 92, 34, p);
  k.dot(_o(1290, 268), 15);
  // Satellite.
  final sx = 640 + math.sin(p.t * .3) * 60;
  k.draw(k.box(_r(sx - 100, 116, 72, 48), 5), Pal.blue, width: 5);
  k.draw(k.box(_r(sx + 28, 116, 72, 48), 5), Pal.blue, width: 5);
  k.draw(k.box(_r(sx - 30, 102, 60, 76), 12), const Color(0xFFD5DEEA), width: 6);
  k.eye(_o(sx, 138), 19, p);

  // Sol, avec un énorme morceau en moins.
  const ground = Color(0xFFF2E3B3);
  const crust = Color(0xFFD9BE7C);
  final bitten = [
    _o(-60, 640), _o(180, 604), _o(420, 584), _o(566, 580),
    _o(588, 640), _o(636, 634), _o(652, 690), _o(706, 686), _o(730, 736), _o(790, 724), _o(846, 740), _o(872, 690), _o(928, 690), _o(944, 636), _o(996, 634), _o(1012, 580),
    _o(1200, 590), _o(1420, 616), _o(1660, 650), _o(1660, 1060), _o(-60, 1060),
  ];
  final soil = k.poly(bitten);
  k.fill(soil, ground);
  k.canvas.save();
  k.canvas.clipPath(soil);
  k.line(k.blob([for (final o in bitten.sublist(3, 16)) o + const Offset(0, 4)], closed: false, tension: .3), color: const Color(0xFFFFB84D), width: 64);
  k.line(k.blob([for (final o in bitten.sublist(3, 16)) o], closed: false, tension: .3), color: const Color(0xFFFFD98A), width: 24);
  for (final (x, y, rx) in [(150.0, 890.0, 90.0), (320.0, 700.0, 50.0), (1240.0, 900.0, 110.0), (1480.0, 860.0, 60.0), (700.0, 960.0, 80.0), (1080.0, 720.0, 44.0)]) {
    k.fill(k.oval(_o(x, y), rx, rx * .34), crust);
    k.stroke([_o(x - rx * .9, y - 4), _o(x, y - rx * .32), _o(x + rx * .9, y - 4)], color: const Color(0xFFAD9150), width: 6);
  }
  k.canvas.restore();
  k.line(soil);
  // La Lune elle-même, vexée, avec un pansement.
  k.eyes(_o(760, 812), 108, 40, Pose(t: p.t, mood: Mood.sad, look: p.look));
  k.canvas.save();
  k.canvas.translate(842, 764);
  k.canvas.rotate(-.35);
  k.draw(k.box(_r(-48, -16, 96, 32), 14), const Color(0xFFF7B98A), width: 5, shade: 0);
  k.draw(k.box(_r(-16, -16, 32, 32), 4), const Color(0xFFFFD9B8), width: 4, shade: 0);
  k.canvas.restore();

  // Drapeau.
  k.stroke([_o(372, 300), _o(374, 470), _o(372, 630)], width: 20);
  k.stroke([_o(372, 300), _o(374, 470), _o(372, 630)], color: const Color(0xFFD5DEEA), width: 8);
  final wave = math.sin(p.t * 2) * 9;
  k.draw(k.blob([_o(380, 296), _o(450, 284 + wave), _o(548, 306 - wave), _o(544, 374), _o(552, 432 - wave), _o(456, 416 + wave), _o(380, 430)]), Pal.tomato);
  k.eyes(_o(462, 344 + wave * .3), 66, 23, p);
  k.stroke([_o(436, 390), _o(462, 398), _o(488, 390)], width: 6);

  // Télescope.
  _shadow(k, _o(206, 846), 270);
  k.stroke([_o(206, 680), _o(120, 842)], width: 15);
  k.stroke([_o(206, 680), _o(210, 846)], width: 15);
  k.stroke([_o(206, 680), _o(292, 842)], width: 15);
  k.canvas.save();
  k.canvas.translate(206, 640);
  k.canvas.rotate(-.5 + math.sin(p.t * .8) * .05);
  k.draw(k.box(_r(-120, -38, 190, 76), 14), Pal.blue);
  k.draw(k.box(_r(56, -52, 74, 104), 14), const Color(0xFF2B4FD0));
  k.draw(k.box(_r(-150, -20, 40, 40), 8), Pal.ink, shade: 0);
  k.eye(_o(108, 0), 42, p);
  k.canvas.restore();

  // Cahier des avis.
  _shadow(k, _o(544, 942), 260);
  k.draw(k.poly([_o(500, 850), _o(588, 850), _o(606, 938), _o(482, 938)]), const Color(0xFF9B6BFF));
  k.draw(k.poly([_o(440, 756), _o(650, 756), _o(630, 858), _o(458, 858)]), Pal.white, shade: .08);
  k.stroke([_o(545, 760), _o(545, 854)], width: 5);
  k.eyes(_o(545, 790), 96, 20, p);
  for (var i = 0; i < 3; i++) {
    k.fill(k.spikes(_o(478 + i * 24, 834), 5, 12, 5, turn: -math.pi / 2), i < 1 ? Pal.mustard : const Color(0xFFCFC6E8));
  }
  k.stroke([_o(570, 834), _o(616, 832)], width: 4);

  // Miettes.
  for (var i = 0; i < 11; i++) {
    final x = 880 + noise(i, 4) * 230, y = 830 + noise(i, 6) * 110, r = 10 + noise(i, 8) * 17;
    k.draw(k.poly([_o(x - r, y + r * .5), _o(x - r * .4, y - r), _o(x + r * .8, y - r * .6), _o(x + r, y + r * .6), _o(x, y + r)]), i.isEven ? const Color(0xFFFFD98A) : const Color(0xFFFFB84D), width: 5, shade: .1);
  }
  k.draw(k.blob([_o(936, 906), _o(950, 852), _o(1004, 838), _o(1046, 872), _o(1036, 916), _o(980, 926)]), const Color(0xFFFFD98A));
  k.eyes(_o(992, 878), 44, 17, p);

  // Voiturette.
  _shadow(k, _o(1340, 800), 430, 44);
  k.stroke([_o(1430, 580), _o(1470, 500)], width: 8);
  k.dot(_o(1472, 496), 13, Pal.tomato);
  k.draw(k.blob([_o(1158, 650), _o(1230, 612), _o(1280, 604), _o(1500, 612), _o(1528, 660), _o(1520, 730), _o(1160, 730)]), Pal.mustard);
  k.draw(k.poly([_o(1290, 608), _o(1322, 536), _o(1430, 536), _o(1446, 608)]), const Color(0xFFBDEBFF), shade: .08);
  k.eyes(_o(1222, 664), 56, 23, p);
  k.stroke([_o(1340, 640), _o(1370, 668), _o(1346, 690)], width: 5);
  for (final x in [1230.0, 1344.0, 1458.0]) {
    k.draw(k.oval(_o(x, 748), 48), Pal.ink, shade: 0);
    k.dot(_o(x, 748), 18, const Color(0xFFD5DEEA));
  }
  _tape(k, _o(-40, 930), _o(330, 1012));
  _tape(k, _o(1180, 1012), _o(1640, 915));
}

// --- Cuisine -------------------------------------------------------------------------

void _cereal(Ink k, Pose p) {
  _flat(k, _r(0, 0, 1600, 700), const Color(0xFFFFD166));
  for (var x = 0; x < 11; x++) {
    for (var y = 0; y < 5; y++) {
      if ((x + y).isEven) k.fill(k.oval(_o(80 + x * 150, 70 + y * 140), 17), const Color(0xFFFFC23D));
    }
  }
  _flat(k, _r(0, 690, 1600, 310), const Color(0xFFEF6C4D));
  for (var i = -12; i < 12; i++) {
    if (i.isOdd) continue;
    k.fill(Path()..addPolygon([_o(800 + i * 90, 690), _o(800 + (i + 1) * 90, 690), _o(800 + (i + 1) * 165, 1000), _o(800 + i * 165, 1000)], true), const Color(0xFFF58468));
  }
  k.stroke([_o(-10, 690), _o(800, 692), _o(1610, 690)]);

  // Fenêtre et pigeon absent.
  k.draw(k.box(_r(574, 124, 300, 236), 18), Pal.white, shade: .08);
  k.fill(k.box(_r(596, 146, 256, 192), 8), const Color(0xFF2A2468));
  for (var i = 0; i < 9; i++) {
    k.canvas.drawCircle(_o(610 + noise(i, 3) * 230, 160 + noise(i, 5) * 110), 3, Paint()..color = Pal.cream);
  }
  k.fill(k.oval(_o(806, 190), 25), Pal.cream);
  for (var i = 0; i < 5; i++) {
    final h = 40 + noise(i, 7) * 60;
    k.fill(Path()..addRect(_r(600.0 + i * 52, 338 - h, 40, h)), const Color(0xFF17132B));
    k.fill(Path()..addRect(_r(610.0 + i * 52, 350 - h, 9, 11)), Pal.mustard);
  }
  k.stroke([_o(724, 146), _o(724, 338)], width: 11);
  k.stroke([_o(724, 146), _o(724, 338)], width: 4, color: Pal.white);
  k.draw(k.box(_r(552, 358, 344, 38), 10), const Color(0xFFE8DFFF));
  k.eyes(_o(664, 336), 50, 19, p);
  for (var i = 0; i < 3; i++) {
    final c = _o(784 + i * 34, 346 - i * 4);
    k.draw(k.blob([c, c + const Offset(14, -20), c + const Offset(42, -28), c + const Offset(24, -4)]), const Color(0xFF8D9FB5), width: 4, shade: 0);
  }

  // Placard et brique de lait renversée.
  k.draw(k.box(_r(1010, 60, 560, 96), 14), const Color(0xFF38B6A0));
  k.stroke([_o(1290, 66), _o(1290, 150)], width: 6);
  k.dot(_o(1262, 110), 9, Pal.mustard);
  k.dot(_o(1318, 110), 9, Pal.mustard);
  k.draw(k.box(_r(1040, 640, 540, 44), 10), const Color(0xFFFFF4DC));
  k.draw(k.box(_r(1060, 680, 500, 60), 6), const Color(0xFF38B6A0));
  k.draw(k.poly([_o(1102, 420), _o(1186, 362), _o(1270, 420), _o(1270, 640), _o(1102, 640)]), Pal.white, shade: .1);
  k.draw(k.poly([_o(1138, 364), _o(1234, 364), _o(1234, 340), _o(1138, 340)]), Pal.blue, width: 6, shade: 0);
  k.stroke([_o(1102, 420), _o(1270, 420)], width: 6);
  k.canvas.save();
  k.canvas.clipRect(_r(1106, 500, 160, 136));
  k.fill(k.blob([_o(1080, 540), _o(1150, 524), _o(1200, 552), _o(1290, 528), _o(1300, 680), _o(1070, 680)]), Pal.blue);
  k.canvas.restore();
  k.eyes(_o(1186, 472), 76, 27, p);
  k.stroke([_o(1166, 512), _o(1186, 518), _o(1206, 512)], width: 6, color: Pal.ink);
  // Plante et grille-pain.
  k.draw(k.box(_r(1370, 552, 150, 90), 24), const Color(0xFFD5DEEA));
  k.draw(k.box(_r(1398, 520, 40, 44), 8), const Color(0xFFE8B66B), width: 5);
  k.draw(k.box(_r(1452, 516, 40, 48), 8), const Color(0xFFE8B66B), width: 5);
  k.eyes(_o(1444, 594), 52, 17, p);

  // Tableau d'aimants.
  k.draw(k.box(_r(74, 216, 234, 300), 16), const Color(0xFF4FD3CB));
  k.draw(k.box(_r(96, 238, 190, 256), 8), Pal.white, shade: .05);
  k.eyes(_o(190, 300), 78, 27, p);
  const tints = [Pal.tomato, Pal.blue, Pal.mint, Pal.gum, Pal.mustard, Color(0xFF9B6BFF)];
  for (var i = 0; i < 6; i++) {
    final c = _o(130 + (i % 3) * 60, 384 + (i ~/ 3) * 62);
    final shape = switch (i % 3) {
      0 => k.poly([c + const Offset(-17, 20), c + const Offset(0, -21), c + const Offset(17, 20)]),
      1 => k.oval(c, 19),
      _ => k.box(Rect.fromCenter(center: c, width: 34, height: 38), 7),
    };
    k.draw(shape, tints[i], width: 5, shade: 0);
  }

  // Téléphone sur trépied, anneau lumineux.
  _shadow(k, _o(420, 894), 230);
  k.stroke([_o(420, 680), _o(352, 890)], width: 11);
  k.stroke([_o(420, 680), _o(420, 896)], width: 11);
  k.stroke([_o(420, 680), _o(488, 890)], width: 11);
  k.canvas.drawCircle(_o(420, 560), 130, Paint()..color = const Color(0x44FFFFFF));
  k.line(k.oval(_o(420, 560), 98), width: 34);
  k.line(k.oval(_o(420, 560), 98), color: Pal.white, width: 20);
  k.draw(k.box(_r(374, 486, 92, 152), 16), Pal.ink, shade: 0);
  k.fill(k.box(_r(384, 500, 72, 122), 6), const Color(0xFFFF8FC7));
  k.eyes(_o(420, 546), 38, 16, p);
  k.draw(k.box(_r(392, 582, 56, 25), 6), Pal.tomato, width: 4, shade: 0);
  if ((p.t * 1.4) % 1 < .6) k.dot(_o(420, 594), 6, Pal.white);

  // Le bol, et ce qui dépasse.
  _shadow(k, _o(790, 868), 540, 56);
  for (final (s, x) in [(-1.0, 716.0), (1.0, 860.0)]) {
    final kick = math.sin(p.t * 1.6 + x) * 6;
    k.limb([_o(x, 620), _o(x + 8 * s, 560), _o(x + 14 * s + kick, 508)], const Color(0xFF3D6BFF), 42);
    k.limb([_o(x + 14 * s + kick, 520), _o(x + 15 * s + kick, 492)], const Color(0xFFFFCFA6), 30);
    final toe = _o(x + 15 * s + kick, 482);
    k.draw(k.blob([for (final o in const [Offset(-24, 18), Offset(-26, -20), Offset(2, -36), Offset(40, -30), Offset(48, -4), Offset(26, 18)]) toe + Offset(o.dx * s, o.dy)]), Pal.tomato);
    k.stroke([toe + Offset(-20 * s, 8), toe + Offset(30 * s, 6)], color: Pal.white, width: 7);
  }
  k.draw(k.oval(_o(790, 628), 254, 58), Pal.white, shade: 0);
  k.fill(k.oval(_o(790, 632), 224, 43), const Color(0xFFFFFBEF));
  for (var i = 0; i < 13; i++) {
    final a = i * 2.4;
    final c = _o(790 + math.cos(a) * (70 + noise(i, 2) * 140), 632 + math.sin(a) * 30 + math.sin(p.t * 1.7 + i) * 3);
    k.line(k.oval(c, 16, 10), width: 17);
    k.line(k.oval(c, 16, 10), color: tints[i % 6], width: 8);
  }
  k.draw(k.blob([_o(534, 636), _o(560, 668), _o(790, 694), _o(1020, 668), _o(1046, 636), _o(1006, 780), _o(900, 862), _o(790, 872), _o(680, 862), _o(574, 780)]), Pal.blue);
  k.line(k.blob([_o(556, 700), _o(790, 736), _o(1024, 700)], closed: false), color: Pal.white, width: 13);
  k.eyes(_o(790, 776), 104, 37, p);
  k.stroke([_o(766, 834), _o(790, 826), _o(814, 834)]);
  k.fill(k.blob([_o(470, 900), _o(560, 876), _o(700, 892), _o(640, 926), _o(510, 930)]), const Color(0xDDFFFBEF));

  // Clavier gamer.
  _shadow(k, _o(1356, 922), 390);
  k.draw(k.box(_r(1258, 700, 210, 116), 14), Pal.ink, shade: 0);
  k.fill(k.box(_r(1272, 714, 182, 86), 6), const Color(0xFF7C5CFF));
  k.eyes(_o(1363, 752), 58, 22, Pose(t: p.t, mood: Mood.angry, look: p.look));
  k.draw(k.poly([_o(1204, 836), _o(1508, 836), _o(1536, 920), _o(1176, 920)]), const Color(0xFF2B2547), shade: 0);
  for (var r = 0; r < 3; r++) {
    for (var c = 0; c < 9; c++) {
      final x = 1214 - r * 8 + c * (31.5 + r * 1.8);
      k.fill(k.box(_r(x, 846 + r * 24.0, 24, 17), 4), tints[(c + r + (p.t * 5).floor()) % 6]);
    }
  }
  _tape(k, _o(-40, 990), _o(360, 940));
  _tape(k, _o(1300, 1016), _o(1640, 950));
}
