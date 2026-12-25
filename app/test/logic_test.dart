import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:totally_not_guilty/art/trial.dart';
import 'package:totally_not_guilty/core/chat.dart';
import 'package:totally_not_guilty/core/share.dart';
import 'package:totally_not_guilty/core/text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('le chat Twitch ne compte que les vrais votes', () {
    String line(String text) => ':ana!ana@ana.tmi.twitch.tv PRIVMSG #chaine :$text';
    expect(TwitchChat.parse(line('!2')), ('ana', 1));
    expect(TwitchChat.parse(line('3 ')), ('ana', 2));
    expect(TwitchChat.parse('@badge-info=;color=#FF0000 ${line('!1')}'), ('ana', 0));
    for (final no in ['!4', '12', 'coucou 2', '!1 !2', '']) {
      expect(TwitchChat.parse(line(no)), isNull, reason: no);
    }
    expect(TwitchChat.parse(':tmi.twitch.tv 001 justinfan :Welcome'), isNull);
  });

  test('le nom de chaîne accepte une adresse collée', () {
    for (final s in ['Ma_Chaine', '@ma_chaine', 'https://www.twitch.tv/Ma_Chaine', ' ma_chaine ']) {
      expect(TwitchChat.clean(s), 'ma_chaine', reason: s);
    }
  });

  test('ponctuation française insécable, code intact', () {
    expect(nbsp('Quoi ? « Moi » !'), 'Quoi\u00A0? «\u00A0Moi\u00A0»\u00A0!');
    expect(nbsp('{"a":1,"b":"http://x.fr/?q=1"}'), '{"a":1,"b":"http://x.fr/?q=1"}');
  });

  test('la bande-son du clip a la bonne durée et ne sature pas', () async {
    for (final right in [true, false]) {
      final show = TrialShow(suspects: const ['rosa', 'kipik', 'fork'], names: const {}, caseTitle: '', french: true, correct: right, accused: 'rosa', culprit: right ? 'rosa' : 'kipik', quote: '', escape: '');
      final pcm = await mixClip(show);
      expect(pcm.length / 22050, closeTo(clipLength, .01));
      final peak = pcm.fold<double>(0, (a, b) => math.max(a, b.abs()));
      expect(peak, inInclusiveRange(.3, 1));
      // Le coup de marteau est bien plus fort que le début du roulement.
      double level(double from, double to) => pcm.sublist((from * 22050).round(), (to * 22050).round()).fold<double>(0, (a, b) => a + b * b) / (to - from);
      expect(level(clipSweep, clipSweep + .3), greaterThan(level(0, .3)));
    }
  });
}
