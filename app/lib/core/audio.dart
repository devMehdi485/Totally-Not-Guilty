import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'app.dart';

final audio = Audio();

/// Musique en boucle, bruitages courts et charabia des suspects.
class Audio {
  Audio();

  /// Coupé pendant les tests automatiques.
  static bool enabled = true;

  AudioPlayer? _music;
  AudioPlayer? _babble;
  final _pool = <AudioPlayer>[];
  int _next = 0;
  String? _track;
  double _duck = 1;
  bool _unlocked = false;

  Future<void> _quiet(Future<void> Function() f) async {
    if (!enabled) return;
    try {
      await f();
    } catch (_) {
      // Un son qui rate ne doit jamais bloquer une partie.
    }
  }

  /// Les navigateurs exigent un geste avant le premier son.
  void unlock() {
    if (_unlocked) return;
    _unlocked = true;
    final t = _track;
    _track = null;
    if (t != null) music(t);
  }

  void music(String? name) {
    if (_track == name) return;
    _track = name;
    if (!_unlocked) return;
    _quiet(() async {
      final p = _music ??= AudioPlayer()..setReleaseMode(ReleaseMode.loop);
      await p.stop();
      if (name != null && app.music > 0) await p.play(AssetSource('audio/music_$name.mp3'), volume: _level);
    });
  }

  double get _level => app.music * .55 * _duck;

  void applyVolume() {
    final p = _music;
    if (p == null) return;
    if (app.music > 0 && p.state != PlayerState.playing && _track != null) {
      final t = _track;
      _track = null;
      music(t);
      return;
    }
    _quiet(() => p.setVolume(_level));
  }

  /// Baisse la musique pendant qu'on parle ou qu'on écoute.
  void duck(bool on) {
    _duck = on ? .3 : 1;
    applyVolume();
  }

  void play(String name, [double gain = 1]) {
    if (!_unlocked || app.sfx <= 0) return;
    _quiet(() async {
      if (_pool.length < 6) _pool.add(AudioPlayer()..setPlayerMode(PlayerMode.mediaPlayer));
      final p = _pool[_next++ % _pool.length];
      await p.stop();
      await p.play(AssetSource('audio/$name.wav'), volume: (app.sfx * gain).clamp(0, 1).toDouble());
    });
  }

  void babble(String suspect) => _quiet(() async {
    final p = _babble ??= AudioPlayer()..setReleaseMode(ReleaseMode.loop);
    await p.stop();
    await p.play(AssetSource('audio/babble_$suspect.wav'), volume: (app.sfx * .8).clamp(0, 1).toDouble());
  });

  void stopBabble() {
    final p = _babble;
    if (p != null) _quiet(p.stop);
  }

  void pauseAll() {
    final p = _music;
    if (p != null) _quiet(p.pause);
    stopBabble();
  }

  void resumeAll() {
    final p = _music;
    if (p != null && _track != null && app.music > 0) _quiet(p.resume);
  }
}
