import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Synthèse vocale du navigateur.
class Tts {
  bool available = globalContext.has('speechSynthesis');
  Completer<bool>? _done;
  web.SpeechSynthesisUtterance? _current;

  static const _female = ['female', 'femme', 'amelie', 'amélie', 'audrey', 'aurelie', 'aurélie', 'marie', 'denise', 'eloise', 'julie', 'hortense', 'samantha', 'victoria', 'karen', 'zira', 'aria', 'jenny', 'moira', 'tessa', 'susan', 'flo', 'sandy', 'shelley', 'grandma'];
  static const _male = ['male', 'homme', 'thomas', 'nicolas', 'henri', 'paul', 'daniel', 'fred', 'alex', 'david', 'mark', 'guy', 'george', 'ralph', 'albert', 'eddy', 'reed', 'rocko', 'grandpa', 'jacques'];

  web.SpeechSynthesisVoice? _pick(String lang, bool female, int slot) {
    final all = web.window.speechSynthesis.getVoices().toDart.where((v) => v.lang.toLowerCase().startsWith(lang)).toList();
    if (all.isEmpty) return null;
    bool matches(web.SpeechSynthesisVoice v, List<String> names) {
      final words = v.name.toLowerCase().split(RegExp(r'[^a-zà-ÿ]+'));
      return words.any(names.contains);
    }

    final fit = all.where((v) => matches(v, female ? _female : _male)).toList();
    final list = fit.isEmpty ? all : fit;
    return list[slot % list.length];
  }

  Future<bool> speak(String text, {required String lang, required double pitch, required double rate, required bool female, required int slot, void Function()? onStart}) async {
    if (!available) return false;
    final synth = web.window.speechSynthesis;
    synth.cancel();
    final done = _done = Completer<bool>();
    final u = _current = web.SpeechSynthesisUtterance(text)
      ..lang = lang == 'fr' ? 'fr-FR' : 'en-US'
      ..pitch = pitch.clamp(0, 2).toDouble()
      ..rate = rate.clamp(.5, 2).toDouble();
    final v = _pick(lang, female, slot);
    if (v != null) u.voice = v;
    var started = false;
    void finish(bool ok) {
      if (!done.isCompleted) done.complete(ok);
    }

    u.onstart = ((web.Event _) {
      started = true;
      onStart?.call();
    }).toJS;
    u.onend = ((web.Event _) => finish(true)).toJS;
    u.onerror = ((web.Event _) => finish(false)).toJS;
    synth.speak(u);
    // Certains navigateurs annoncent la synthèse vocale mais ne parlent jamais.
    Timer(const Duration(milliseconds: 1800), () {
      if (!started && !done.isCompleted) {
        if (_current == u) synth.cancel();
        available = web.window.speechSynthesis.getVoices().toDart.isNotEmpty;
        finish(false);
      }
    });
    return done.future.timeout(Duration(seconds: 6 + text.length ~/ 6), onTimeout: () => false);
  }

  Future<void> stop() async {
    if (_done?.isCompleted == false) _done!.complete(false);
    if (available) web.window.speechSynthesis.cancel();
  }
}
