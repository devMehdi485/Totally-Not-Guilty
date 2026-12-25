import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Ink;
import 'package:qr/qr.dart';

import '../art/suspects.dart';
import '../core/app.dart';
import '../core/audio.dart';
import '../core/chat.dart';
import '../core/session.dart';
import '../ui/kit.dart';

/// Régie du mode streamer : ouvre un vote, additionne le chat Twitch et la page de vote.
class StreamDesk extends ChangeNotifier {
  StreamDesk(this.s);
  final Session s;

  String? code, url, error;
  bool open = false, starting = false, chatOn = false;
  List<int> web = const [0, 0, 0];
  final _chat = <String, int>{};
  TwitchChat? _twitch;
  Timer? _poll;
  bool _dead = false;

  List<int> get votes => [for (var i = 0; i < 3; i++) web[i] + _chat.values.where((v) => v == i).length];
  int get total => votes.fold(0, (a, b) => a + b);

  /// Suspect en tête, ou rien en cas d'égalité ou d'absence de votes.
  String? get favourite {
    final v = votes, top = v.reduce(math.max);
    if (top == 0 || v.where((x) => x == top).length > 1) return null;
    return s.info.suspects[v.indexOf(top)].id;
  }

  void _changed() {
    if (!_dead) notifyListeners();
  }

  Future<void> start() async {
    starting = true;
    error = null;
    _changed();
    try {
      if (code == null) {
        final j = await app.api.post('/api/rooms', {'gameId': s.game.id});
        code = j['code'];
        url = j['url'];
      }
      await app.api.post('/api/rooms/$code/open');
      if (_dead) return;
      _chat.clear();
      web = const [0, 0, 0];
      open = true;
      audio.play('gavel');
      final channel = TwitchChat.clean(app.twitch);
      if (channel.isNotEmpty) {
        _twitch = TwitchChat(
          channel,
          onVote: (voter, choice) {
            _chat[voter] = choice;
            _changed();
          },
          onState: (v) {
            chatOn = v;
            _changed();
          },
        );
        unawaited(_twitch!.open());
      }
      _poll = Timer.periodic(const Duration(milliseconds: 1500), (_) => _read());
    } catch (e) {
      error = errorText(e);
    }
    starting = false;
    _changed();
  }

  Future<void> _read() async {
    try {
      final j = await app.api.get('/api/rooms/$code');
      web = [for (final o in j['options'] as List) o['n'] as int];
      _changed();
    } catch (_) {
      // Un relevé manqué se rattrape au suivant.
    }
  }

  Future<void> stop() async {
    if (!open) return;
    open = false;
    _poll?.cancel();
    _twitch?.close();
    _twitch = null;
    chatOn = false;
    _changed();
    try {
      await app.api.post('/api/rooms/$code/close');
      await _read();
    } catch (_) {
      // Le vote expire tout seul côté serveur.
    }
  }

  @override
  void dispose() {
    _dead = true;
    unawaited(stop());
    super.dispose();
  }
}

/// Colonne de droite en mode streamer : place pour la webcam, vote en direct.
class StreamerColumn extends StatelessWidget {
  const StreamerColumn(this.desk, this.s, {super.key});
  final StreamDesk desk;
  final Session s;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const WebcamSlot(),
      const SizedBox(height: 12),
      Expanded(child: SingleChildScrollView(child: VotePanel(desk))),
    ],
  );
}

String votesText(int n) => n == 1 ? '1 vote' : '$n votes';

/// Emplacement libre : le streamer y pose sa caméra dans son logiciel de diffusion.
class WebcamSlot extends StatelessWidget {
  const WebcamSlot({super.key});
  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 10,
    child: Container(
      decoration: BoxDecoration(
        color: Pal.night,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Pal.paper, width: 4),
      ),
      padding: const EdgeInsets.all(14),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const InkIcon(Glyph.film, size: 34, color: Pal.paper),
          const SizedBox(height: 8),
          Text(tr('Ta webcam ici', 'Your webcam here'), style: T.shout(19, color: Pal.paper)),
          const SizedBox(height: 4),
          Text(tr('Dépose-la dans ton logiciel de stream', 'Drop it here in your streaming app'), textAlign: TextAlign.center, style: T.body(13, color: Pal.paper)),
        ],
      ),
    ),
  );
}

class VotePanel extends StatelessWidget {
  const VotePanel(this.desk, {super.key, this.compact = false});
  final StreamDesk desk;
  final bool compact;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: desk,
    builder: (context, _) {
      final started = desk.code != null;
      return InkBox(
        radius: 22,
        lift: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const InkIcon(Glyph.people, size: 24),
                const SizedBox(width: 8),
                Expanded(child: Text(tr('Vote du public', 'Audience vote'), style: T.shout(20))),
                if (desk.open) Tag(tr('EN DIRECT', 'LIVE'), color: Pal.tomato, fg: Pal.ink, size: 12),
              ],
            ),
            const SizedBox(height: 10),
            if (!started) ...[
              Text(
                app.twitch.isEmpty
                    ? tr('Ton public vote sur une page, par QR code. Avec Twitch, ajoute ta chaîne dans les réglages : le chat vote avec !1, !2, !3.', 'Your audience votes on a page, by QR code. On Twitch, add your channel in settings: chat votes with !1, !2, !3.')
                    : tr('Ton chat vote avec !1, !2 ou !3. Ceux qui ne sont pas sur Twitch passent par le QR code.', 'Chat votes with !1, !2 or !3. Everyone else uses the QR code.'),
                style: T.body(15),
              ),
              const SizedBox(height: 12),
            ] else ...[
              for (final (i, p) in desk.s.info.suspects.indexed) _VoteBar(i + 1, p.id, p.name, desk.votes[i], desk.total),
              const SizedBox(height: 6),
              Text(votesText(desk.total), style: T.body(14, weight: 700), textAlign: TextAlign.center),
              if (app.twitch.isNotEmpty && desk.open) Text(desk.chatOn ? tr('Chat Twitch connecté', 'Twitch chat connected') : tr('Connexion au chat Twitch…', 'Connecting to Twitch chat…'), style: T.body(13), textAlign: TextAlign.center),
              const SizedBox(height: 10),
              if (desk.open && !compact) ...[
                Center(child: QrView(desk.url!, size: 150)),
                const SizedBox(height: 6),
                SelectableText(desk.url!.replaceFirst(RegExp('^https?://'), ''), textAlign: TextAlign.center, style: T.type(14, bold: true)),
                Center(
                  child: TextButton(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: desk.url!));
                      toast(context, tr('Lien copié', 'Link copied'));
                    },
                    child: Text(tr('Copier le lien', 'Copy link'), style: T.body(14, color: Pal.blue, weight: 700)),
                  ),
                ),
              ],
            ],
            if (desk.error != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(desk.error!, style: T.body(14, color: const Color(0xFFB3200F), weight: 700))),
            InkButton(
              desk.open ? tr('Fermer le vote', 'Close the vote') : (started ? tr('Revoter', 'Vote again') : tr('Lancer le vote', 'Start the vote')),
              color: desk.open ? Pal.tomato : Pal.mint,
              size: BtnSize.small,
              busy: desk.starting,
              expand: true,
              onTap: desk.open ? desk.stop : desk.start,
            ),
          ],
        ),
      );
    },
  );
}

class _VoteBar extends StatelessWidget {
  const _VoteBar(this.n, this.id, this.name, this.votes, this.total);
  final int n, votes, total;
  final String id, name;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Semantics(
      label: '$name : $votes',
      excludeSemantics: true,
      child: Container(
        height: 44,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Pal.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 3),
        ),
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutBack,
                width: total == 0 ? 0 : box.maxWidth * votes / total,
                color: suspectColors[id],
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Text('!$n', style: T.shout(18)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(name, style: T.body(15, weight: 700), overflow: TextOverflow.ellipsis)),
                      Text(total == 0 ? '0' : '${(votes * 100 / total).round()} %', style: T.shout(16)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class QrView extends StatelessWidget {
  const QrView(this.data, {super.key, required this.size});
  final String data;
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: tr('QR code du vote', 'Vote QR code'),
    child: CustomPaint(size: Size.square(size), painter: _QrPainter(data)),
  );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data) : _qr = QrImage(QrCode(payload: QrPayload.fromString(data)));
  final String data;
  final QrImage _qr;
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = Pal.white);
    final n = _qr.moduleCount;
    final u = s.width / (n + 4);
    final p = Paint()..isAntiAlias = false;
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (_qr.isDark(y, x)) canvas.drawRect(Rect.fromLTWH((x + 2) * u, (y + 2) * u, u + .4, u + .4), p);
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter o) => o.data != data;
}
