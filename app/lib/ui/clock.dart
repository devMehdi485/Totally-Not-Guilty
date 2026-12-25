import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

import '../core/app.dart';

/// Horloges d'animation partagées. Elles ne tournent que si quelque chose les regarde.
class Beat extends ChangeNotifier {
  Beat(this._start, this._stop);
  final VoidCallback _start, _stop;
  int _n = 0;

  void pulse() => notifyListeners();

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    if (_n++ == 0) _start();
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (--_n == 0) _stop();
  }
}

abstract final class Clock {
  static final _watch = Stopwatch()..start();

  /// Fige le temps, pour des images reproductibles.
  static double? frozen;
  static double get now => frozen ?? _watch.elapsedMicroseconds / 1e6;

  static Ticker? _ticker;
  static Timer? _timer;

  /// Chaque image : personnages, transitions.
  static final Beat fast = Beat(() => (_ticker = Ticker((_) => fast.pulse())).start(), () {
    _ticker?.dispose();
    _ticker = null;
  });

  /// Sept fois par seconde : le trait qui tremble.
  static final Beat boil = Beat(
    () => _timer = Timer.periodic(const Duration(milliseconds: 143), (_) {
      if (!app.calm) boil.pulse();
    }),
    () => _timer?.cancel(),
  );
}
