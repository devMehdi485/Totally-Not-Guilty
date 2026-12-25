import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'app.dart';
import 'audio.dart';
import 'models.dart';
import 'tts_native.dart' if (dart.library.js_interop) 'tts_web.dart';

final voice = Voice();

/// La parole : les suspects parlent, le joueur parle, jamais les deux en même temps.
class Voice extends ChangeNotifier {
  final _tts = Tts();
  final _stt = SpeechToText();

  /// Suspect en train de parler.
  String? speaking;
  int _turn = 0;
  final _clock = Stopwatch()..start();

  bool? micReady;
  bool listening = false;
  String heard = '';
  void Function(String text)? _onHeard;

  /// Ouverture de bouche, calculée : aucun appareil ne donne le volume de sa synthèse vocale.
  double mouth(String id) {
    if (speaking != id) return 0;
    final t = _clock.elapsedMilliseconds / 1000;
    final v = math.sin(t * 17.3) * .5 + math.sin(t * 11.1 + 1) * .35 + math.sin(t * 5.3) * .25;
    return (.42 + v * .75).clamp(0, 1).toDouble();
  }

  Duration _readingTime(String text) => Duration(milliseconds: 700 + text.length * 48);

  /// Fait parler un suspect. Se termine quand il a fini, ou qu'on l'a coupé.
  Future<void> say(SuspectInfo s, String text, {bool scream = false}) async {
    await hush();
    final turn = ++_turn;
    speaking = s.id;
    audio.duck(true);
    notifyListeners();
    // Les astérisques et émojis se lisent, ils ne se disent pas.
    final spoken = text.replaceAll(RegExp(r'[*_~#\u{1F000}-\u{1FAFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true), ' ').trim();
    var done = false;
    if (app.voice == VoiceMode.speech && _tts.available) {
      done = await _tts.speak(
        spoken,
        lang: app.lang,
        pitch: s.pitch * (scream ? 1.25 : 1),
        rate: s.rate * (scream ? 1.12 : 1),
        female: s.female,
        slot: s.id.codeUnits.fold(0, (a, b) => a + b),
      );
    }
    if (turn != _turn) return;
    if (!done && !_tts.available || app.voice != VoiceMode.speech) {
      if (app.voice != VoiceMode.off) audio.babble(s.id);
      await Future<void>.delayed(_readingTime(text));
      if (turn != _turn) return;
      audio.stopBabble();
    }
    speaking = null;
    audio.duck(listening);
    notifyListeners();
  }

  Future<void> hush() async {
    _turn++;
    if (speaking == null) return;
    speaking = null;
    audio.stopBabble();
    await _tts.stop();
    audio.duck(listening);
    notifyListeners();
  }

  // --- Micro -------------------------------------------------------------------

  Future<bool> prepareMic() async {
    if (micReady == true) return true;
    try {
      micReady = await _stt.initialize(
        onStatus: (s) {
          if (s == 'done') _endListening();
          // Le texte final arrive parfois juste après la fin de l'écoute.
          if (s == 'notListening') Timer(const Duration(milliseconds: 700), _endListening);
        },
        onError: (e) => _endListening(),
      );
    } catch (_) {
      micReady = false;
    }
    notifyListeners();
    return micReady!;
  }

  /// Écoute une phrase. [onHeard] reçoit le texte final, une seule fois.
  Future<bool> listen(void Function(String text) onHeard) async {
    await hush();
    if (!await prepareMic()) return false;
    heard = '';
    listening = true;
    _onHeard = onHeard;
    audio.duck(true);
    notifyListeners();
    try {
      await _stt.listen(
        onResult: (r) {
          heard = r.recognizedWords;
          notifyListeners();
          if (r.finalResult) _endListening();
        },
        listenOptions: SpeechListenOptions(
          localeId: app.french ? 'fr_FR' : 'en_US',
          pauseFor: const Duration(milliseconds: 2200),
          listenFor: const Duration(seconds: 15),
          listenMode: ListenMode.dictation,
        ),
      );
      return true;
    } catch (_) {
      _onHeard = null;
      _endListening();
      micReady = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> stopListening() async {
    if (!listening) return;
    try {
      await _stt.stop();
    } catch (_) {
      // Déjà arrêté.
    }
    // Laisse au moteur le temps de rendre sa dernière version du texte.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    _endListening();
  }

  Future<void> cancelListening() async {
    _onHeard = null;
    await stopListening();
  }

  void _endListening() {
    if (!listening) return;
    listening = false;
    audio.duck(speaking != null);
    final cb = _onHeard;
    _onHeard = null;
    notifyListeners();
    if (cb != null && heard.trim().isNotEmpty) cb(heard.trim());
  }
}
