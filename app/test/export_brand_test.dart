// Génère toutes les images de marque : icônes Android et web, aperçu de partage, visuel du Play Store.
// Lancer depuis app/ :  EXPORT_BRAND=1 flutter test test/export_brand_test.dart
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:totally_not_guilty/art/brand.dart';
import 'package:totally_not_guilty/art/ink.dart';
import 'package:totally_not_guilty/art/suspects.dart';

import 'brand_sheet_test.dart' show loadFonts;

Future<void> save(String path, int w, int h, void Function(Canvas c, Size s) paint) async {
  final rec = PictureRecorder();
  final size = Size(w.toDouble(), h.toDouble());
  paint(Canvas(rec), size);
  final img = await rec.endRecording().toImage(w, h);
  final png = await img.toByteData(format: ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void icon(Canvas c, Size s, {bool background = true, double scale = 1}) => paintIcon(c, Offset.zero & s, background: background, scale: scale);

/// Affiche large : le logo à gauche, le tapissage à droite.
void banner(Canvas c, Size s, {double logo = .47}) {
  c.drawRect(Offset.zero & s, Paint()..color = Pal.blue);
  paintHeightChart(c, s, line: const Color(0x2EFFFFFF), step: s.height / 9);
  const cast = [('plumeone', Mood.smug), ('mamie', Mood.nervous), ('fredo', Mood.panic), ('rosa', Mood.smug)];
  final size = s.height * .8;
  for (final (i, (id, mood)) in cast.indexed) {
    final x = s.width * .565 + i * s.width * .132;
    paintSuspect(c, Rect.fromCenter(center: Offset(x, s.height - size * .53), width: size * .9, height: size * 1.08), id, Pose(t: 1.3 + i, mood: mood, stress: mood == Mood.smug ? 0 : .7, look: const Offset(-.8, -.1)));
  }
  final w = s.width * logo;
  paintLogo(c, Rect.fromLTWH(s.width * .035, (s.height - w / logoRatio) / 2, w, w / logoRatio), 1.3, look: const Offset(.9, .1));
}

void main() {
  test('exporte les images de marque', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadFonts();
    const res = 'android/app/src/main/res';
    for (final (dpi, k) in [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
      final dir = '$res/mipmap-$dpi';
      final big = (108 * k).round(), small = (48 * k).round();
      await save('$dir/ic_launcher.png', small, small, (c, s) {
        c.clipRRect(RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.width * .22)));
        icon(c, s, scale: .92);
      });
      // Zone sûre des icônes adaptatives : les deux tiers du centre.
      await save('$dir/ic_launcher_foreground.png', big, big, (c, s) => icon(c, s, background: false, scale: .74));
      await save('$dir/ic_launcher_background.png', big, big, (c, s) => c.drawRect(Offset.zero & s, Paint()..color = Pal.mustard));
      await save('$dir/ic_launcher_monochrome.png', big, big, (c, s) {
        final u = s.width / 108;
        final eye = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * u
          ..color = const Color(0xFFFFFFFF);
        for (final x in [40.0, 69.0]) {
          c
            ..drawCircle(Offset(x * u, 50 * u), 13 * u, eye)
            ..drawCircle(Offset((x + 5) * u, 49 * u), 5.5 * u, Paint()..color = const Color(0xFFFFFFFF));
        }
        final mouth = Path()..moveTo(40 * u, 75 * u);
        for (var i = 1; i <= 5; i++) {
          mouth.lineTo((40 + i * 5.8) * u, (i.isOdd ? 71 : 76) * u);
        }
        c.drawPath(mouth, eye..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round);
      });
      await save('$dir/launch_logo.png', (260 * k).round(), (260 * k / logoRatio).round(), (c, s) => paintLogo(c, Offset.zero & s, 1.3, look: const Offset(.8, 0)));
    }
    await save('web/icons/Icon-192.png', 192, 192, (c, s) => icon(c, s, scale: .92));
    await save('web/icons/Icon-512.png', 512, 512, (c, s) => icon(c, s, scale: .92));
    await save('web/icons/Icon-maskable-192.png', 192, 192, (c, s) => icon(c, s, scale: .74));
    await save('web/icons/Icon-maskable-512.png', 512, 512, (c, s) => icon(c, s, scale: .74));
    await save('web/favicon.png', 64, 64, (c, s) => icon(c, s, background: false, scale: 1.12));
    await save('web/logo.png', 860, (860 / logoRatio).round(), (c, s) => paintLogo(c, Offset.zero & s, 1.3, look: const Offset(.8, 0)));
    await save('web/og.png', 1200, 630, banner);
    await save('../store/icon-512.png', 512, 512, (c, s) => icon(c, s, scale: .92));
    await save('../store/feature-1024x500.png', 1024, 500, banner);
  }, skip: Platform.environment['EXPORT_BRAND'] == null);
}
