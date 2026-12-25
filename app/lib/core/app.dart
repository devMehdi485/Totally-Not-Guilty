import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'audio.dart';
import 'models.dart';
import 'text.dart';

/// État global : réglages, compte, catalogue.
final app = AppState();

/// Texte dans la langue du joueur.
String tr(String fr, String en) => app.french ? nbsp(fr) : en;

enum VoiceMode { speech, babble, off }

class AppState extends ChangeNotifier {
  Api api = Api();
  late SharedPreferences _prefs;
  bool ready = false;
  String? bootError;
  Catalog? catalog;
  Me? me;

  String lang = 'fr';
  bool get french => lang == 'fr';
  double music = .5;
  double sfx = .8;
  VoiceMode voice = VoiceMode.speech;
  bool haptics = true;
  bool calm = false;
  bool bigText = false;
  bool streamer = false;
  bool webcamRight = true;
  String twitch = '';
  bool onboarded = false;

  Future<void> boot() async {
    _prefs = await SharedPreferences.getInstance();
    final system = PlatformDispatcher.instance.locale.languageCode;
    lang = _prefs.getString('lang') ?? (system == 'fr' ? 'fr' : 'en');
    music = _prefs.getDouble('music') ?? .5;
    sfx = _prefs.getDouble('sfx') ?? .8;
    voice = VoiceMode.values[_prefs.getInt('voice') ?? 0];
    haptics = _prefs.getBool('haptics') ?? true;
    calm = _prefs.getBool('calm') ?? PlatformDispatcher.instance.accessibilityFeatures.disableAnimations;
    bigText = _prefs.getBool('bigText') ?? false;
    streamer = _prefs.getBool('streamer') ?? false;
    webcamRight = _prefs.getBool('webcamRight') ?? true;
    twitch = _prefs.getString('twitch') ?? '';
    onboarded = _prefs.getBool('onboarded') ?? false;
    api.token = _prefs.getString('token');
    await connect();
  }

  /// Ouvre (ou reprend) la session. Rejouable tant que le serveur ne répond pas.
  Future<void> connect() async {
    bootError = null;
    ready = false;
    notifyListeners();
    try {
      if (api.token != null) {
        try {
          me = Me(await api.get('/api/me'));
        } on ApiError catch (e) {
          if (e.status != 401) rethrow;
          api.token = null;
        }
      }
      if (api.token == null) await _session(await api.post('/api/session'));
      await loadCatalog();
      ready = true;
    } on ApiError catch (e) {
      bootError = e.code;
    }
    notifyListeners();
  }

  Future<void> _session(Json j) async {
    api.token = j['token'];
    me = Me(j['me']);
    await _prefs.setString('token', api.token!);
  }

  Future<void> loadCatalog() async {
    catalog = Catalog(await api.get('/api/catalog?lang=$lang'));
    notifyListeners();
  }

  Future<void> refreshMe() async {
    me = Me(await api.get('/api/me'));
    notifyListeners();
  }

  void setMe(Json j) {
    me = Me(j);
    notifyListeners();
  }

  bool unlockedCase(CaseInfo c) => c.free || (me?.grants.contains('case_${c.id}') ?? false);
  bool unlockedTwist(TwistInfo t) => t.free || (me?.grants.contains('twists') ?? false);
  bool owns(Product p) => p.grants.every((g) => me?.grants.contains(g) ?? false);
  bool get dailyDone => me?.lastDaily != null && me!.lastDaily == catalog?.today;

  Future<void> register(String email, String password) async => setMe(await api.post('/api/auth/register', {'email': email, 'password': password}));

  Future<void> login(String email, String password) async {
    await _session(await api.post('/api/auth/login', {'email': email, 'password': password}));
    notifyListeners();
  }

  Future<void> askReset(String email) => api.post('/api/auth/reset', {'email': email, 'lang': lang});

  Future<void> confirmReset(String email, String code, String password) async {
    await _session(await api.post('/api/auth/reset/confirm', {'email': email, 'code': code, 'password': password}));
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await api.post('/api/auth/logout');
    } on ApiError catch (_) {
      // La session expire d'elle-même côté serveur.
    }
    await _forget();
  }

  Future<void> deleteAccount() async {
    await api.call('DELETE', '/api/me');
    await _forget();
  }

  Future<void> _forget() async {
    api.token = null;
    await _prefs.remove('token');
    await connect();
  }

  // --- Réglages ---------------------------------------------------------------

  Future<void> setLang(String v) async {
    lang = v;
    unawaited(_prefs.setString('lang', v));
    notifyListeners();
    try {
      await loadCatalog();
    } on ApiError catch (_) {
      // Le catalogue précédent reste affiché.
    }
  }

  void update(void Function() change) {
    change();
    _prefs
      ..setDouble('music', music)
      ..setDouble('sfx', sfx)
      ..setInt('voice', voice.index)
      ..setBool('haptics', haptics)
      ..setBool('calm', calm)
      ..setBool('bigText', bigText)
      ..setBool('streamer', streamer)
      ..setBool('webcamRight', webcamRight)
      ..setString('twitch', twitch)
      ..setBool('onboarded', onboarded);
    audio.applyVolume();
    notifyListeners();
  }

  void buzz([int strength = 0]) {
    if (!haptics || kIsWeb) return;
    switch (strength) {
      case 0:
        HapticFeedback.selectionClick();
      case 1:
        HapticFeedback.mediumImpact();
      default:
        HapticFeedback.heavyImpact();
    }
  }

  void track(String name) => unawaited(api.post('/api/event', {'name': name}).catchError((_) => <String, dynamic>{}));
}

/// Message lisible pour un code d'erreur du serveur.
String errorText(Object e) {
  final code = e is ApiError ? e.code : 'unknown';
  return switch (code) {
    'offline' => tr('Le commissariat ne répond pas. Vérifie ta connexion.', 'The station isn’t answering. Check your connection.'),
    'bad_email' => tr('Cet e-mail a l’air louche.', 'That email looks suspicious.'),
    'weak_password' => tr('Mot de passe trop court : 8 caractères minimum.', 'Password too short: 8 characters minimum.'),
    'email_taken' => tr('Cet e-mail a déjà un compte. Connecte-toi.', 'This email already has an account. Log in.'),
    'already_registered' => tr('Tu as déjà un compte.', 'You already have an account.'),
    'bad_credentials' => tr('E-mail ou mot de passe incorrect.', 'Wrong email or password.'),
    'bad_code' => tr('Ce code est faux ou périmé.', 'That code is wrong or expired.'),
    'slow_down' => tr('Doucement, l’ami. Réessaie dans une minute.', 'Easy there. Try again in a minute.'),
    'daily_limit' => tr('Tu as assez enquêté pour aujourd’hui. Reviens demain !', 'That’s enough detecting for today. Come back tomorrow!'),
    'locked' => tr('Ce dossier est sous clé. Passe à la boutique.', 'This file is locked. Visit the shop.'),
    'no_questions' => tr('Plus de questions ! C’est l’heure du procès.', 'Out of questions! Time for the trial.'),
    'account_required' => tr('Crée un compte pour garder tes achats partout.', 'Create an account to keep your purchases everywhere.'),
    _ => tr('Quelque chose a glissé sur une peau de banane. Réessaie.', 'Something slipped on a banana peel. Try again.'),
  };
}
