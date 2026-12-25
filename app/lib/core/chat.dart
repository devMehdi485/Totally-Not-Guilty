import 'dart:async';
import 'dart:math' as math;

import 'package:web_socket_channel/web_socket_channel.dart';

/// Lit le chat Twitch d'une chaîne, sans connexion ni autorisation, et n'en retient que les votes.
class TwitchChat {
  TwitchChat(this.channel, {required this.onVote, required this.onState});
  final String channel;
  final void Function(String voter, int choice) onVote;
  final void Function(bool connected) onState;

  static const _url = String.fromEnvironment('TWITCH_WS', defaultValue: 'wss://irc-ws.chat.twitch.tv:443');
  WebSocketChannel? _ws;
  Timer? _retry;
  bool _closed = false;

  /// « Ma Chaîne », « twitch.tv/machaine » et « @machaine » donnent le même nom.
  static String clean(String s) => s.trim().toLowerCase().split('/').last.replaceAll(RegExp('[^a-z0-9_]'), '');

  static final _line = RegExp(r'^(?:@\S+ )?:(\w+)!\S+ PRIVMSG #\S+ :\s*!?([1-3])\s*$');

  /// Rend (pseudo, choix de 0 à 2) si la ligne est un vote.
  static (String, int)? parse(String line) {
    final m = _line.firstMatch(line.trimRight());
    return m == null ? null : (m[1]!, int.parse(m[2]!) - 1);
  }

  Future<void> open() async {
    if (_closed) return;
    try {
      final ws = _ws = WebSocketChannel.connect(Uri.parse(_url));
      await ws.ready;
      if (_closed) return close();
      ws.sink
        ..add('NICK justinfan${10000 + math.Random().nextInt(80000)}')
        ..add('JOIN #$channel');
      ws.stream.listen(
        (data) {
          for (final line in '$data'.split('\r\n')) {
            if (line.startsWith('PING')) ws.sink.add('PONG :tmi.twitch.tv');
            if (line.contains(' 366 ')) onState(true);
            final v = parse(line);
            if (v != null) onVote(v.$1, v.$2);
          }
        },
        onDone: _again,
        onError: (_) => _again(),
      );
    } catch (_) {
      _again();
    }
  }

  void _again() {
    if (_closed) return;
    onState(false);
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 4), open);
  }

  void close() {
    _closed = true;
    _retry?.cancel();
    _ws?.sink.close();
  }
}
