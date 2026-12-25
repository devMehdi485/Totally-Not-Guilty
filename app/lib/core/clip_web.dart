import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'share.dart';

const _types = ['video/mp4;codecs=avc1.42E01F,mp4a.40.2', 'video/mp4;codecs=avc1.42E01F,opus', 'video/mp4', 'video/webm;codecs=vp9,opus', 'video/webm;codecs=vp8,opus', 'video/webm'];

/// Filme le clip en temps réel dans le navigateur, son compris.
class ClipEncoder {
  ClipEncoder({required this.width, required this.height, required this.seconds, required this.frame, required this.sound, required this.rate, required this.onProgress});
  final int width, height, rate;
  final double seconds;
  final Future<Uint8List> Function(double t) frame;
  final Float32List sound;
  final void Function(double) onProgress;

  static String? get _type => globalContext.has('MediaRecorder') ? _types.where((t) => web.MediaRecorder.isTypeSupported(t)).firstOrNull : null;
  static bool get supported => _type != null;

  Future<SharedFile?> run() async {
    final type = _type;
    if (type == null) return null;
    web.AudioContext? ctx;
    try {
      final canvas = web.HTMLCanvasElement()
        ..width = width
        ..height = height;
      final c2d = canvas.getContext('2d')! as web.CanvasRenderingContext2D;
      Future<void> show(double t) async {
        final px = await frame(t);
        c2d.putImageData(web.ImageData(px.buffer.asUint8ClampedList().toJS, width, height.toJS), 0, 0);
      }

      await show(0);
      ctx = web.AudioContext();
      final buffer = ctx.createBuffer(1, sound.length, rate.toDouble());
      buffer.copyToChannel(sound.toJS, 0);
      final out = ctx.createMediaStreamDestination();
      final source = ctx.createBufferSource()
        ..buffer = buffer
        ..connect(out);
      final stream = canvas.captureStream(30);
      stream.addTrack(out.stream.getAudioTracks().toDart.first);
      final rec = web.MediaRecorder(stream, web.MediaRecorderOptions(mimeType: type, videoBitsPerSecond: 5000000, audioBitsPerSecond: 128000));
      final chunks = <web.Blob>[];
      final stopped = Completer<void>();
      rec.ondataavailable = ((web.BlobEvent e) {
        if (e.data.size > 0) chunks.add(e.data);
      }).toJS;
      rec.onstop = ((web.Event _) => stopped.complete()).toJS;
      rec.start(500);
      source.start();
      final clock = Stopwatch()..start();
      while (true) {
        final t = clock.elapsedMilliseconds / 1000;
        if (t >= seconds) break;
        await show(t);
        onProgress(t / seconds);
        // Rend la main au navigateur entre deux images.
        await Future<void>.delayed(const Duration(milliseconds: 4));
      }
      rec.stop();
      await stopped.future.timeout(const Duration(seconds: 5));
      final mime = type.split(';').first;
      final blob = web.Blob(chunks.toJS, web.BlobPropertyBag(type: mime));
      final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();
      if (bytes.isEmpty) return null;
      return SharedFile(bytes, mime, 'totally-not-guilty.${mime.split('/').last}');
    } catch (_) {
      return null;
    } finally {
      ctx?.close();
    }
  }
}

/// Partage natif si le navigateur sait faire, sinon téléchargement. Rend vrai si la feuille s'est ouverte.
Future<bool> shareBytes(SharedFile f, String text) async {
  final blob = web.Blob([f.bytes.toJS].toJS, web.BlobPropertyBag(type: f.mime));
  final file = web.File([blob].toJS, f.name, web.FilePropertyBag(type: f.mime));
  final data = web.ShareData(files: [file].toJS, text: text);
  final nav = web.window.navigator as JSObject;
  if (nav.has('canShare') && web.window.navigator.canShare(data)) {
    try {
      await web.window.navigator.share(data).toDart;
      return true;
    } catch (e) {
      if ('$e'.contains('AbortError')) return true;
    }
  }
  final url = web.URL.createObjectURL(blob);
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = f.name;
  web.document.body!.append(a);
  a
    ..click()
    ..remove();
  Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  return false;
}

Future<void> openWhatsApp(String text) async => web.window.open('https://wa.me/?text=${Uri.encodeComponent(text)}', '_blank');
