import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:totally_not_guilty/art/scenes.dart';

void main() {
  final out = Platform.environment['ART_OUT'];

  testWidgets('chaque scène se dessine et garde ses indices dans le cadre', (tester) async {
    await tester.runAsync(() async {
      final rec = PictureRecorder();
      final canvas = Canvas(rec);
      final ids = scenes.keys.toList();
      for (var i = 0; i < ids.length; i++) {
        final r = Rect.fromLTWH((i % 2) * 1280.0, (i ~/ 2) * 800.0, 1280, 800);
        paintScene(canvas, r, ids[i], 2.3);
        final spots = scenes[ids[i]]!.spots;
        expect(spots, hasLength(6));
        final frame = Offset.zero & sceneSize;
        for (final a in spots.values) {
          expect(frame.contains(a.topLeft) && frame.contains(a.bottomRight - const Offset(1, 1)), isTrue);
          for (final b in spots.values) {
            if (a != b) expect(a.contains(b.center), isFalse, reason: '${ids[i]} : $a recouvre $b');
          }
        }
      }
      final img = await rec.endRecording().toImage(2560, 1600);
      if (out != null) {
        final png = await img.toByteData(format: ImageByteFormat.png);
        File('$out/scenes.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });
}
