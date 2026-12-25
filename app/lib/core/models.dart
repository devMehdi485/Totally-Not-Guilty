import '../art/ink.dart' show Mood;

typedef Json = Map<String, dynamic>;

List<T> _list<T>(dynamic v, T Function(Json) f) => [for (final e in (v as List? ?? const [])) f(e as Json)];
List<String> _strings(dynamic v) => [for (final e in (v as List? ?? const [])) e as String];

Mood moodOf(String? s) => Mood.values.firstWhere((m) => m.name == s, orElse: () => Mood.calm);

class Named {
  const Named(this.id, this.name);
  factory Named.motive(Json j) => Named(j['id'], j['text']);
  factory Named.spot(Json j) => Named(j['id'], j['name']);
  final String id;
  final String name;
}

class SuspectInfo {
  SuspectInfo(Json j)
    : id = j['id'],
      name = j['name'],
      role = j['role'],
      bio = j['bio'],
      pitch = (j['voice']['pitch'] as num).toDouble(),
      rate = (j['voice']['rate'] as num).toDouble(),
      female = j['voice']['gender'] == 'f',
      scream = j['scream'],
      motives = _list(j['motives'], Named.motive);
  final String id, name, role, bio, scream;
  final double pitch, rate;
  final bool female;
  final List<Named> motives;
}

class CaseInfo {
  CaseInfo(Json j)
    : id = j['id'],
      free = j['free'],
      title = j['title'],
      hook = j['hook'],
      place = j['place'],
      time = j['time'],
      victim = j['victim']['name'],
      victimState = j['victim']['state'],
      flash = _strings(j['flash']),
      truths = j['truths'],
      spots = _list(j['hotspots'], Named.spot),
      suspects = _list(j['suspects'], SuspectInfo.new);
  final String id, title, hook, place, time, victim, victimState;
  final bool free;
  final List<String> flash;
  final int truths;
  final List<Named> spots;
  final List<SuspectInfo> suspects;

  SuspectInfo suspect(String id) => suspects.firstWhere((s) => s.id == id);
}

class TwistInfo {
  TwistInfo(Json j) : id = j['id'], free = j['free'] ?? true, name = j['name'], text = j['text'];
  final String id, name, text;
  final bool free;
}

class Product {
  Product(Json j) : sku = j['sku'], cents = j['cents'], name = j['name'], text = j['text'], grants = _strings(j['grants']);
  final String sku, name, text;
  final int cents;
  final List<String> grants;
}

class Catalog {
  Catalog(Json j)
    : today = j['today'],
      site = j['site'] ?? '',
      dailyCase = j['daily']['caseId'],
      dailyTwist = j['daily']['twist'],
      stripe = j['payments']['stripe'],
      google = j['payments']['google'],
      testPay = j['payments']['test'],
      twists = _list(j['twists'], TwistInfo.new),
      products = _list(j['products'], Product.new),
      cases = _list(j['cases'], CaseInfo.new);

  /// Nom du site affiché sur les images partagées, « jeu.fr ».
  final String site;
  final String today, dailyCase, dailyTwist;
  final bool stripe, google, testPay;
  final List<TwistInfo> twists;
  final List<Product> products;
  final List<CaseInfo> cases;

  CaseInfo caseOf(String id) => cases.firstWhere((c) => c.id == id);
  TwistInfo twist(String id) => twists.firstWhere((t) => t.id == id);
}

class Me {
  Me(Json j)
    : id = j['id'],
      email = j['email'],
      xp = j['progress']['xp'] ?? 0,
      games = j['progress']['games'] ?? 0,
      wins = j['progress']['wins'] ?? 0,
      mythos = j['progress']['mythos'] ?? 0,
      streak = j['progress']['streak'] ?? 0,
      lastDaily = j['progress']['lastDaily'],
      solved = {for (final e in ((j['progress']['solved'] ?? {}) as Map).entries) e.key as String: _strings(e.value)},
      bestRank = {for (final e in ((j['progress']['bestRank'] ?? {}) as Map).entries) e.key as String: e.value as String},
      skus = _strings(j['skus']),
      grants = _strings(j['grants']);
  final String id;
  final String? email, lastDaily;
  final int xp, games, wins, mythos, streak;
  final Map<String, List<String>> solved;
  final Map<String, String> bestRank;
  final List<String> skus, grants;

  /// Un niveau coûte un peu plus cher que le précédent.
  int get level {
    var n = 1, need = 100, left = xp;
    while (left >= need) {
      left -= need;
      need += 50;
      n++;
    }
    return n;
  }

  double get levelProgress {
    var need = 100, left = xp;
    while (left >= need) {
      left -= need;
      need += 50;
    }
    return left / need;
  }
}

class LogLine {
  LogLine(Json j) : mine = j['who'] == 'detective', text = j['text'], mood = moodOf(j['emotion']);
  final bool mine;
  final String text;
  final Mood mood;
}

class SuspectState {
  SuspectState(Json j)
    : id = j['id'],
      opened = j['opened'],
      cracked = j['cracked'],
      stress = (j['stress'] as num) / 100,
      log = _list(j['log'], LogLine.new),
      claim = j['claim'],
      crack = j['crack'],
      cleared = j['cleared'],
      saw = j['saw'];
  final String id;
  final bool opened, cracked, cleared;
  final double stress;
  final List<LogLine> log;
  final String? claim, crack, saw;
}

class Finding {
  Finding(Json j) : id = j['id'], name = j['name'], title = j['title'], text = j['text'];
  final String id, name, title, text;
}

class Verdict {
  Verdict(Json j)
    : accused = j['accused'],
      culprit = j['culprit'],
      correct = j['correct'],
      motiveOk = j['motiveOk'],
      evidenceOk = j['evidenceOk'],
      score = j['score'],
      rank = j['rank'],
      xp = j['xp'],
      newTruth = j['newTruth'],
      motive = j['motive'],
      evidence = j['evidence'],
      story = j['story'],
      escape = j['escape'],
      report = j['report'];
  final String accused, culprit, rank, motive, evidence, story, report;
  final bool correct, motiveOk, evidenceOk, newTruth;
  final int score, xp;
  final String? escape;
}

class Game {
  Game(Json j)
    : id = j['id'],
      caseId = j['caseId'],
      lang = j['lang'],
      daily = j['daily'] != null && j['daily'] != false,
      twist = TwistInfo(j['twist']),
      questionsLeft = j['questionsLeft'],
      maxQuestions = j['maxQuestions'],
      mythos = [for (final m in j['mythos']) m as bool],
      found = _list(j['found'], Finding.new),
      suspects = _list(j['suspects'], SuspectState.new),
      verdict = j['verdict'] == null ? null : Verdict(j['verdict']);
  final String id, caseId, lang;
  final bool daily;
  final TwistInfo twist;
  final int questionsLeft, maxQuestions;
  final List<bool> mythos;
  final List<Finding> found;
  final List<SuspectState> suspects;
  final Verdict? verdict;

  SuspectState suspect(String id) => suspects.firstWhere((s) => s.id == id);
  bool has(String spot) => found.any((f) => f.id == spot);
}

class Reply {
  Reply(Json j) : text = j['reply'], mood = moodOf(j['emotion']), game = Game(j['game']);
  final String text;
  final Mood mood;
  final Game game;
}
