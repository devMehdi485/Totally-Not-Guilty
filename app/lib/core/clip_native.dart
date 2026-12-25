import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'share.dart';

/// Encode le clip avec le matériel du téléphone (H.264 + AAC dans un MP4).
class ClipEncoder {
  ClipEncoder({required this.width, required this.height, required this.seconds, required this.frame, required this.sound, required this.rate, required this.onProgress});
  final int width, height, rate;
  final double seconds;
  final Future<Uint8List> Function(double t) frame;
  final Float32List sound;
  final void Function(double) onProgress;

  static const _channel = MethodChannel('totallynotguilty/clip');
  static bool get supported => Platform.isAndroid;

  Future<SharedFile?> run() async {
    const fps = 24;
    final total = (seconds * fps).round();
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/totally-not-guilty.mp4';
      final pcm = Int16List.fromList([for (final v in sound) (v.clamp(-1, 1) * 32767).round()]);
      await _channel.invokeMethod<void>('start', {'path': path, 'width': width, 'height': height, 'fps': fps, 'rate': rate, 'pcm': pcm.buffer.asUint8List()});
      for (var i = 0; i < total; i++) {
        await _channel.invokeMethod<void>('frame', {'index': i, 'rgba': await frame(i / fps)});
        onProgress((i + 1) / total);
      }
      await _channel.invokeMethod<void>('finish');
      return SharedFile(await File(path).readAsBytes(), 'video/mp4', 'totally-not-guilty.mp4');
    } catch (_) {
      try {
        await _channel.invokeMethod<void>('cancel');
      } catch (_) {
        // Rien n'était ouvert.
      }
      return null;
    }
  }
}

/// Ouvre la feuille de partage du téléphone. Rend vrai si elle s'est ouverte.
Future<bool> shareBytes(SharedFile f, String text) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/${f.name}');
  await file.writeAsBytes(f.bytes, flush: true);
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: f.mime)], text: text));
  return true;
}

Future<void> openWhatsApp(String text) => launchUrl(Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}'), mode: LaunchMode.externalApplication);
