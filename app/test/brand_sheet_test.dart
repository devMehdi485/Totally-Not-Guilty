import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:totally_not_guilty/art/brand.dart';
import 'package:totally_not_guilty/art/ink.dart';

Future<void> loadFonts() async {
  for (final (family, files) in [
    ('Bagel Fat One', ['BagelFatOne-Regular.ttf']),
    ('Gabarito', ['Gabarito.ttf']),
    ('Courier Prime', ['CourierPrime-Regular.ttf', 'CourierPrime-Bold.ttf']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(File('assets/fonts/$f').readAsBytes().then((b) => ByteData.sublistView(b)));
    }
    await loader.load();
  }
}

void main() {
  final out = Platform.environment['ART_OUT'];
  testWidgets('logo, icône et tampons se dessinent', (tester) async {
    await tester.runAsync(() async {
      await loadFonts();
      final rec = PictureRecorder();
      final c = Canvas(rec);
      c.drawRect(const Rect.fromLTWH(0, 0, 1800, 700), Paint()..color = Pal.blue);
      paintHeightChart(c, const Size(1800, 700), line: const Color(0x33FFFFFF), step: 90);
      paintLogo(c, const Rect.fromLTWH(40, 40, 1000, 600), 1.3, look: const Offset(.9, 0));
      paintIcon(c, const Rect.fromLTWH(1100, 40, 300, 300));
      paintIcon(c, const Rect.fromLTWH(1420, 40, 96, 96));
      paintIcon(c, const Rect.fromLTWH(1540, 40, 48, 48));
      paintStamp(c, 'COUPABLE', const Offset(1280, 520), 330);
      paintStamp(c, 'TOTALLY\nNOT GUILTY', const Offset(1620, 420), 300, color: const Color(0xFF14A37C));
      final img = await rec.endRecording().toImage(1800, 700);
      expect(img.height, 700);
      if (out != null) {
        final png = await img.toByteData(format: ImageByteFormat.png);
        File('$out/brand.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });
}
