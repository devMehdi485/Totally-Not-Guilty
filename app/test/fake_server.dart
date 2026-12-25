import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:totally_not_guilty/core/api.dart';
import 'package:totally_not_guilty/core/app.dart';
import 'package:totally_not_guilty/core/audio.dart';
import 'package:totally_not_guilty/ui/clock.dart';

Map<String, dynamic> fixture(String name) => jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as Map<String, dynamic>;

/// Réponses enregistrées du vrai serveur (tools/make_fixtures.mjs).
class FakeServer {
  FakeServer({this.lang = 'fr', this.down = false});
  final String lang;
  bool down;
  final calls = <String>[];

  http.Client get client => MockClient((r) async {
    calls.add('${r.method} ${r.url.path}');
    if (down) throw const SocketException('éteint');
    final p = r.url.path;
    final Object body = switch (p) {
      '/api/session' => fixture('session'),
      '/api/me' => (fixture('session')['me'] as Map),
      '/api/auth/register' => {...(fixture('session')['me'] as Map), 'email': (jsonDecode(r.body) as Map)['email']},
      '/api/catalog' => fixture('catalog_${r.url.queryParameters['lang']}'),
      '/api/games' => fixture('game_new_$lang'),
      '/api/rooms' => {'code': 'ABCDE', 'url': 'http://localhost/vote/ABCDE'},
      _ when p.endsWith('/accuse') => fixture('verdict_$lang'),
      _ when p.endsWith('/ask') || p.endsWith('/react') => fixture('reply_$lang'),
      _ when p.endsWith('/challenge') => {'ok': true, 'game': fixture('game_mid_$lang')},
      _ when p.contains('/games/') => fixture('game_mid_$lang'),
      _ when p.contains('/rooms/') => {
        'open': true,
        'round': 1,
        'total': 5,
        'options': [
          for (final (i, n) in [2, 3, 0].indexed) {'id': '$i', 'name': '$i', 'n': n},
        ],
      },
      _ => <String, dynamic>{},
    };
    return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
  });
}

Future<FakeServer> bootApp({String lang = 'fr', Map<String, Object> prefs = const {}, bool down = false}) async {
  Audio.enabled = false;
  Clock.frozen = 3.2;
  SharedPreferences.setMockInitialValues({'lang': lang, 'voice': 2, 'onboarded': true, ...prefs});
  final server = FakeServer(lang: lang, down: down);
  app.api = Api(server.client);
  await app.boot();
  return server;
}
