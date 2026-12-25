import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'models.dart';
import 'text.dart';

class ApiError implements Exception {
  ApiError(this.code, [this.status = 0]);
  final String code;
  final int status;
  @override
  String toString() => code;
}

/// Adresse du serveur. Le site et l'API partagent la même adresse par défaut ;
/// l'app Android la reçoit à la compilation : --dart-define=API_BASE=https://…
String get apiBase {
  const fixed = String.fromEnvironment('API_BASE');
  if (fixed.isNotEmpty) return fixed.replaceAll(RegExp(r'/+$'), '');
  return kIsWeb ? Uri.base.origin : 'http://10.0.2.2:8080';
}

class Api {
  Api([http.Client? client]) : _http = client ?? http.Client();
  final http.Client _http;
  String? token;

  Future<Json> call(String method, String path, [Json? body]) async {
    final req = http.Request(method, Uri.parse('$apiBase$path'))
      ..headers['accept'] = 'application/json'
      ..headers.addAll({if (token != null) 'authorization': 'Bearer $token'});
    if (method != 'GET') {
      req.headers['content-type'] = 'application/json';
      req.body = jsonEncode(body ?? const {});
    }
    late http.Response res;
    try {
      res = await http.Response.fromStream(await _http.send(req).timeout(const Duration(seconds: 25)));
    } catch (_) {
      throw ApiError('offline');
    }
    Json data = const {};
    try {
      final decoded = jsonDecode(nbsp(utf8.decode(res.bodyBytes)));
      if (decoded is Json) data = decoded;
    } catch (_) {
      // Une page d'erreur d'hébergeur n'est pas du JSON : on garde le code HTTP.
    }
    if (res.statusCode >= 400) throw ApiError(data['error'] as String? ?? 'http_${res.statusCode}', res.statusCode);
    return data;
  }

  Future<Json> get(String path) => call('GET', path);
  Future<Json> post(String path, [Json? body]) => call('POST', path, body);
}
