import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import '../art/trial.dart';
import 'clip_native.dart' if (dart.library.js_interop) 'clip_web.dart';

export 'clip_native.dart' if (dart.library.js_interop) 'clip_web.dart' show shareBytes, openWhatsApp;

class SharedFile {
  const SharedFile(this.bytes, this.mime, this.name);
  final Uint8List bytes;
  final String mime, name;
}

Future<ui.Image> _draw(int w, int h, void Function(ui.Canvas, ui.Size) paint) async {
  final rec = ui.PictureRecorder();
  final size = ui.Size(w.toDouble(), h.toDouble());
  paint(ui.Canvas(rec), size);
  final pic = rec.endRecording();
  final img = await pic.toImage(w, h);
  pic.dispose();
  return img;
}

/// Image verticale 1080 × 1920, prête pour TikTok et les statuts WhatsApp.
Future<SharedFile> makePoster(TrialShow show) async {
  final img = await _draw(1080, 1920, (c, s) => paintPoster(c, s, show));
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return SharedFile(data!.buffer.asUint8List(), 'image/png', 'totally-not-guilty.png');
}

bool get clipSupported => ClipEncoder.supported;

/// Clip vertical d'une dizaine de secondes, avec le son. Rend null si l'appareil ne sait pas l'encoder.
Future<SharedFile?> makeClip(TrialShow show, {required void Function(double) onProgress}) async {
  const w = 720, h = 1280;
  final sound = await mixClip(show);
  Future<Uint8List> frame(double t) async {
    final img = await _draw(w, h, (c, s) => paintClip(c, s, show, t));
    final data = await img.toByteData();
    img.dispose();
    return data!.buffer.asUint8List();
  }

  return ClipEncoder(width: w, height: h, seconds: clipLength, frame: frame, sound: sound, rate: 22050, onProgress: onProgress).run();
}

Float32List readWav(ByteData d) {
  // En-tête standard de 44 octets, mono 16 bits : c'est notre propre script qui écrit ces fichiers.
  final n = (d.lengthInBytes - 44) ~/ 2;
  return Float32List.fromList([for (var i = 0; i < n; i++) d.getInt16(44 + i * 2, Endian.little) / 32768]);
}

/// Bande-son du clip, mélangée à partir des bruitages du jeu.
Future<Float32List> mixClip(TrialShow show) async {
  const rate = 22050;
  final out = Float32List((clipLength * rate).ceil());
  Future<void> put(String name, double at, double gain, {double? length}) async {
    final x = readWav(await rootBundle.load('assets/audio/$name.wav'));
    final start = (at * rate).round();
    final n = length == null ? x.length : (length * rate).round();
    for (var i = 0; i < n && start + i < out.length; i++) {
      final fade = length == null ? 1.0 : ((n - i) / (rate * .08)).clamp(0, 1).toDouble();
      out[start + i] += x[i % x.length] * gain * fade;
    }
  }

  const slam = clipSweep;
  await put('drumroll', 0, .7, length: clipSweep);
  await put('slam', slam, .9);
  await put('gasp', slam + .15, .5);
  if (show.correct) {
    await put('scream', slam + .45, .55);
    await put('babble_${show.accused}', slam + 2.0, .8, length: 2.9);
    await put('win', slam + clipSlam - .1, .6);
  } else {
    await put('stamp', slam + 1.5, .9);
    await put('babble_${show.accused}', slam + 1.9, .8, length: 1.7);
    await put('babble_${show.culprit}', slam + 3.8, .7, length: 1.3);
    await put('lose', slam + clipSlam - .5, .6);
  }
  for (var i = 0; i < out.length; i++) {
    final v = out[i];
    // Écrêtage doux.
    out[i] = v / (1 + v.abs() * .35);
  }
  return out;
}
