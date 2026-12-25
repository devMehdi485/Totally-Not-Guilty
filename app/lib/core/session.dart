import 'dart:async';

import 'package:flutter/foundation.dart';

import '../art/ink.dart' show Mood;
import 'api.dart';
import 'app.dart';
import 'audio.dart';
import 'models.dart';
import 'voice.dart';

/// Une partie en cours, côté joueur. Le serveur garde la vérité ; ici, on met en scène.
class Session extends ChangeNotifier {
  Session(this.game) : info = app.catalog!.caseOf(game.caseId);

  Game game;
  final CaseInfo info;

  /// Suspect sur la chaise.
  String? current;

  /// En attente d'une réponse du serveur.
  bool thinking = false;

  /// Dernière réplique affichée en grand.
  String line = '';
  Mood mood = Mood.calm;

  /// Dernière question posée, montrée au public.
  String question = '';
  String? error;
  bool _dead = false;

  static Future<Session> start({String? caseId, String? twist, bool daily = false}) async {
    final j = await app.api.post('/api/games', daily ? {'daily': true, 'lang': app.lang} : {'caseId': caseId, 'lang': app.lang, 'twist': ?twist});
    return Session(Game(j));
  }

  SuspectInfo? get suspect => current == null ? null : info.suspect(current!);
  SuspectState? get state => current == null ? null : game.suspect(current!);
  bool get over => game.verdict != null;

  String _path(String action) => '/api/games/${game.id}/$action';

  void _changed() {
    if (!_dead) notifyListeners();
  }

  @override
  void dispose() {
    _dead = true;
    voice
      ..cancelListening()
      ..hush();
    super.dispose();
  }

  /// Fouille un objet. Rend la pièce à conviction, déjà trouvée ou non.
  Future<Finding> search(String spot) async {
    if (!game.has(spot)) {
      game = Game(await app.api.post(_path('search'), {'hotspot': spot}));
      _changed();
    }
    return game.found.firstWhere((f) => f.id == spot);
  }

  /// Fait asseoir un suspect. À la première visite, il donne sa version officielle.
  Future<void> seat(String id) async {
    if (current == id && state!.opened) return;
    await voice.hush();
    current = id;
    error = null;
    question = '';
    final fresh = !state!.opened;
    if (!fresh) {
      final last = state!.log.lastWhere((l) => !l.mine, orElse: () => state!.log.last);
      line = last.text;
      mood = last.mood;
      _changed();
      return;
    }
    line = '';
    mood = Mood.calm;
    thinking = true;
    _changed();
    try {
      game = Game(await app.api.post(_path('open'), {'suspectId': id}));
      if (_dead || current != id) return;
      final last = state!.log.last;
      _speak(last.text, last.mood);
    } catch (e) {
      error = errorText(e);
    } finally {
      thinking = false;
      _changed();
    }
  }

  void _speak(String text, Mood m, {bool scream = false}) {
    line = text;
    mood = m;
    _changed();
    unawaited(voice.say(suspect!, text, scream: scream));
  }

  /// Rejoue la dernière réplique.
  void repeat() {
    if (line.isNotEmpty && suspect != null) unawaited(voice.say(suspect!, line));
  }

  Future<void> ask(String text) async {
    if (thinking || current == null || text.trim().isEmpty) return;
    final id = current!;
    await voice.hush();
    thinking = true;
    question = text.trim();
    error = null;
    _changed();
    try {
      final r = Reply(await app.api.post(_path('ask'), {'suspectId': id, 'text': text}));
      game = r.game;
      if (_dead || current != id) return;
      _speak(r.text, r.mood);
    } catch (e) {
      error = errorText(e);
      audio.play('nope', .5);
    } finally {
      thinking = false;
      _changed();
    }
  }

  /// « MYTHO ! » : oppose une preuve à la version officielle. Vrai si le mensonge casse.
  Future<bool> challenge(String evidence) async {
    final id = current!;
    await voice.hush();
    error = null;
    final j = await app.api.post(_path('challenge'), {'suspectId': id, 'evidenceId': evidence});
    game = Game(j['game']);
    _changed();
    return j['ok'] as bool;
  }

  /// Réaction improvisée après un MYTHO ou un verdict.
  Future<Reply?> react() async {
    try {
      final r = Reply(await app.api.post(_path('react')));
      game = r.game;
      _changed();
      return r;
    } on ApiError catch (_) {
      return null;
    }
  }

  void perform(Reply r, {bool scream = false}) => _speak(r.text, r.mood, scream: scream);

  void setThinking(bool v) {
    thinking = v;
    _changed();
  }

  Future<Verdict> accuse(String suspectId, String motive, String? evidence) async {
    await voice.hush();
    final j = await app.api.post(_path('accuse'), {'suspectId': suspectId, 'motiveId': motive, 'evidenceId': evidence ?? 'none'});
    game = Game(j['game']);
    current = suspectId;
    _changed();
    unawaited(app.refreshMe().catchError((_) {}));
    return game.verdict!;
  }

  Future<void> report(String text, String reason) => app.api.post('/api/report', {'gameId': game.id, 'suspectId': current ?? '', 'content': text, 'reason': reason});

  // --- Aide au joueur ---------------------------------------------------------------

  /// Questions toutes prêtes, pour ne jamais rester sec devant le micro.
  List<String> get ideas {
    final s = current;
    if (s == null) return const [];
    final asked = {for (final l in state!.log) if (l.mine) l.text};
    final others = info.suspects.where((x) => x.id != s).toList();
    final v = info.victim;
    return [
      tr('Tu étais où à ${info.time} ?', 'Where were you at ${info.time}?'),
      tr('Tu lui en voulais, à $v ?', 'Did you have a grudge against $v?'),
      tr('Et ${others[0].name}, tu l’as vu faire quoi ?', 'What was ${others[0].name} up to?'),
      tr('Pourquoi tu transpires ?', 'Why are you sweating?'),
      tr('${others[1].name}, tu lui fais confiance ?', 'Do you trust ${others[1].name}?'),
      tr('Regarde-moi dans les yeux. C’est toi ?', 'Look me in the eyes. Was it you?'),
      tr('Tu me prends pour un jambon ?', 'Do I look like a ham to you?'),
      tr('T’as un talent caché ?', 'Got any hidden talents?'),
    ].where((q) => !asked.contains(q)).toList();
  }
}
