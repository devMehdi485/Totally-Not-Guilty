import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';

/// Synthèse vocale du téléphone.
class Tts {
  final _tts = FlutterTts();
  List<Map<String, String>> _voices = const [];
  bool _ready = false;
  bool available = true;
  Completer<bool>? _done;

  Future<void> _init() async {
    if (_ready) return;
    _ready = true;
    _tts
      ..setCompletionHandler(() => _finish(true))
      ..setCancelHandler(() => _finish(false))
      ..setErrorHandler((_) => _finish(false));
    try {
      final v = await _tts.getVoices as List?;
      _voices = [for (final e in v ?? const []) Map<String, String>.from((e as Map).map((k, x) => MapEntry('$k', '$x')))];
    } catch (_) {
      _voices = const [];
    }
  }

  void _finish(bool ok) {
    if (_done?.isCompleted == false) _done!.complete(ok);
  }

  /// Rend vrai si la phrase a été dite en entier. [slot] répartit les voix entre suspects.
  Future<bool> speak(String text, {required String lang, required double pitch, required double rate, required bool female, required int slot, void Function()? onStart}) async {
    await _init();
    final locale = lang == 'fr' ? 'fr-FR' : 'en-US';
    try {
      if (await _tts.isLanguageAvailable(locale) != true) {
        available = false;
        return false;
      }
      await _tts.setLanguage(locale);
      final mine = [for (final v in _voices) if ((v['locale'] ?? '').toLowerCase().startsWith(lang) && v['network_required'] != '1') v]
        ..sort((a, b) => (a['name'] ?? '').compareTo(b['name'] ?? ''));
      if (mine.length > 1) {
        final v = mine[slot % mine.length];
        await _tts.setVoice({'name': v['name']!, 'locale': v['locale']!});
      }
      await _tts.setPitch(pitch.clamp(.5, 2));
      // Sur Android, 0.5 est le débit normal.
      await _tts.setSpeechRate((rate * .5).clamp(.2, 1));
      _done = Completer();
      _tts.setStartHandler(() => onStart?.call());
      await _tts.speak(text);
      return await _done!.future.timeout(Duration(seconds: 6 + text.length ~/ 6), onTimeout: () => false);
    } catch (_) {
      available = false;
      return false;
    }
  }

  Future<void> stop() async {
    _finish(false);
    try {
      await _tts.stop();
    } catch (_) {
      // Rien à arrêter.
    }
  }
}
