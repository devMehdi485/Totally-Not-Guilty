import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:totally_not_guilty/art/trial.dart';

import 'brand_sheet_test.dart' show loadFonts;

void main() {
  final out = Platform.environment['ART_OUT'];
  const base = {'rosa': 'Rosa Piquetout', 'kipik': 'DJ Kipik', 'fork': 'Maître Fourchette'};
  const ok = TrialShow(
    suspects: ['rosa', 'kipik', 'fork'], names: base, caseTitle: 'Le marié a fait POP', french: true, accused: 'rosa', correct: true, culprit: 'rosa', rank: 'S', site: 'totallynotguilty.app',
    quote: 'OUI C’EST MOI ! Il allait partir avec une MONTGOLFIÈRE ! Une montgolfière, inspecteur ! Elle est GONFLÉE cette histoire !',
  );
  const ko = TrialShow(
    suspects: ['rosa', 'kipik', 'fork'], names: base, caseTitle: 'Le marié a fait POP', french: true, accused: 'fork', culprit: 'kipik', rank: 'D',
    quote: 'Je suis scandalisé, et légèrement flatté. Quatre dents, inspecteur. QUATRE.', escape: 'Merci inspecteur ! Je mixe à Ibiza ce soir, bisous !',
  );
  testWidgets('le procès se dessine en portrait et en paysage', (tester) async {
    await tester.runAsync(() async {
      await loadFonts();
      final rec = PictureRecorder();
      final c = Canvas(rec);
      void at(Rect r, void Function(Size) f) {
        c.save();
        c.translate(r.left, r.top);
        f(r.size);
        c.restore();
      }

      const p = Size(360, 640), l = Size(800, 450);
      at(const Offset(0, 0) & p, (s) => paintTrial(c, s, ok, Act.sweep, 1.2, clock: 1.2, prompt: true));
      at(const Offset(360, 0) & p, (s) => paintTrial(c, s, ok, Act.slam, 1.6, clock: 5, talk: .8));
      at(const Offset(720, 0) & p, (s) => paintTrial(c, s, ko, Act.slam, 4.8, clock: 8, talk: .5));
      at(const Offset(1080, 0) & p, (s) => paintPoster(c, s, ok));
      at(const Offset(1440, 0) & p, (s) => paintTrial(c, s, ok, Act.end, 1, clock: 9));
      at(const Offset(0, 640) & l, (s) => paintTrial(c, s, ok, Act.sweep, 1.2, clock: 1.2, prompt: true));
      at(const Offset(800, 640) & l, (s) => paintTrial(c, s, ok, Act.slam, 1.6, clock: 5, talk: .8));
      at(const Offset(0, 1090) & l, (s) => paintTrial(c, s, ko, Act.slam, 4.8, clock: 8, talk: .5));
      at(const Offset(800, 1090) & l, (s) => paintPoster(c, s, ko));
      final img = await rec.endRecording().toImage(1800, 1540);
      expect(img.width, 1800);
      if (out != null) {
        final png = await img.toByteData(format: ImageByteFormat.png);
        File('$out/trial.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  });
}
