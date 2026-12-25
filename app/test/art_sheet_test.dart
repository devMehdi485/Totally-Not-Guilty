import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:totally_not_guilty/art/ink.dart';
import 'package:totally_not_guilty/art/suspects.dart';

/// Planche contact des suspects. `ART_OUT=dossier flutter test test/art_sheet_test.dart` écrit les images.
void main() {
  final out = Platform.environment['ART_OUT'];

  testWidgets('chaque suspect se dessine dans toutes ses humeurs', (tester) async {
    await tester.runAsync(() async {
      const poses = [
        Pose(t: 1.3),
        Pose(t: 2.1, talk: .8, mood: Mood.smug, look: Offset(.6, 0)),
        Pose(t: 3.4, stress: .6, mood: Mood.nervous),
        Pose(t: 4.45, stress: 1, cracked: true, mood: Mood.panic, talk: .9),
      ];
      final rec = PictureRecorder();
      final canvas = Canvas(rec);
      final ids = suspectArt.keys.toList();
      const w = 260.0, h = 312.0;
      for (var i = 0; i < ids.length; i++) {
        for (var m = 0; m < poses.length; m++) {
          final r = Rect.fromLTWH((i % 3) * w * 4 + m * w, (i ~/ 3) * h, w, h);
          canvas.drawRect(r, Paint()..color = suspectColors[ids[i]]!.withValues(alpha: .45));
          canvas.save();
          canvas.clipRect(r);
          paintSuspect(canvas, r.deflate(8), ids[i], poses[m]);
          canvas.restore();
        }
      }
      final img = await rec.endRecording().toImage((w * 12).toInt(), (h * 4).toInt());
      expect(img.width, w * 12);
      if (out != null) {
        final png = await img.toByteData(format: ImageByteFormat.png);
        File('$out/suspects.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });
}
