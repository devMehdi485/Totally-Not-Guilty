import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../art/ink.dart';

enum Glyph { back, close, mic, keyboard, send, gear, cart, book, search, lock, star, share, eyeOff, play, volume, trophy, person, check, flame, tv, gavel, bolt, flag, download, refresh, people, hand, dice, film, image, phone, arrow, heart, stop, mail }

/// Icônes dessinées au même trait que le reste du jeu.
class InkIcon extends StatelessWidget {
  const InkIcon(this.glyph, {super.key, this.size = 24, this.color = Pal.ink});
  final Glyph glyph;
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: CustomPaint(size: Size.square(size), painter: _IconPainter(glyph, color)));
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.glyph, this.color);
  final Glyph glyph;
  final Color color;

  @override
  bool shouldRepaint(_IconPainter o) => o.glyph != glyph || o.color != color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final k = Ink(canvas, w: 2.7, wob: .22, still: true);
    Offset o(double x, double y) => Offset(x, y);
    void l(List<Offset> p) => k.line(k.poly(p, closed: false), color: color);
    void s(List<Offset> p) => k.stroke(p, color: color);
    void f(Path p) => k.fill(p, color);
    void ring(double x, double y, double r) => k.line(k.oval(o(x, y), r), color: color);
    Rect r(double x, double y, double w, double h) => Rect.fromLTWH(x, y, w, h);
    void outline(Rect b, double rad) => k.line(k.box(b, rad), color: color);
    switch (glyph) {
      case Glyph.back:
        l([o(14.5, 4.5), o(7, 12), o(14.5, 19.5)]);
      case Glyph.arrow:
        l([o(9.5, 4.5), o(17, 12), o(9.5, 19.5)]);
      case Glyph.close:
        l([o(5.5, 5.5), o(18.5, 18.5)]);
        l([o(18.5, 5.5), o(5.5, 18.5)]);
      case Glyph.mic:
        f(k.box(r(8, 2, 8, 12), 4));
        s([o(4.8, 11), o(7, 16), o(12, 17.6), o(17, 16), o(19.2, 11)]);
        l([o(12, 17.6), o(12, 21.8)]);
      case Glyph.keyboard:
        outline(r(2, 5.5, 20, 13), 3);
        for (final x in [6.5, 10.2, 13.9, 17.5]) {
          k.dot(o(x, 10), 1.2, color);
        }
        l([o(7.5, 14.6), o(16.5, 14.6)]);
      case Glyph.send:
        f(k.poly([o(2.5, 3.5), o(22, 12), o(2.5, 20.5), o(6.5, 12)]));
      case Glyph.gear:
        f(k.spikes(o(12, 12), 7.4, 11.2, 8, turn: .39));
        canvas.drawCircle(o(12, 12), 3.4, Paint()..color = color.computeLuminance() > .5 ? Pal.ink : Pal.paper);
      case Glyph.cart:
        l([o(2, 4), o(5.5, 4), o(8, 15), o(18.5, 15), o(21, 7.2), o(6.4, 7.2)]);
        k.dot(o(9, 19.6), 1.9, color);
        k.dot(o(17.4, 19.6), 1.9, color);
      case Glyph.book:
        s([o(12, 6), o(7, 4), o(2.5, 5)]);
        s([o(12, 6), o(17, 4), o(21.5, 5)]);
        l([o(2.5, 5), o(2.5, 19), o(12, 20.5), o(21.5, 19), o(21.5, 5)]);
        l([o(12, 6), o(12, 20)]);
      case Glyph.search:
        ring(10, 10, 6.6);
        l([o(15, 15), o(21, 21)]);
      case Glyph.lock:
        f(k.box(r(4, 10.5, 16, 11), 3));
        s([o(7.5, 10.5), o(7.8, 5), o(12, 2.6), o(16.2, 5), o(16.5, 10.5)]);
      case Glyph.star:
        f(k.spikes(o(12, 12.6), 4.8, 11, 5, turn: -math.pi / 2));
      case Glyph.share:
        l([o(18, 5), o(6, 12), o(18, 19)]);
        for (final p in [o(18, 5), o(6, 12), o(18, 19)]) {
          k.dot(p, 3.3, color);
        }
      case Glyph.eyeOff:
        s([o(2, 12), o(7, 6.6), o(12, 5.4), o(17, 6.6), o(22, 12), o(17, 17.4), o(12, 18.6), o(7, 17.4), o(2, 12)]);
        k.dot(o(12, 12), 2.9, color);
        l([o(4, 20.5), o(20, 3.5)]);
      case Glyph.play:
        f(k.poly([o(6, 3.5), o(20.5, 12), o(6, 20.5)]));
      case Glyph.stop:
        f(k.box(r(5, 5, 14, 14), 3));
      case Glyph.volume:
        f(k.poly([o(2.5, 9), o(6.5, 9), o(12, 4), o(12, 20), o(6.5, 15), o(2.5, 15)]));
        s([o(15.5, 8.5), o(17.2, 12), o(15.5, 15.5)]);
        s([o(18.8, 5.5), o(21.6, 12), o(18.8, 18.5)]);
      case Glyph.trophy:
        f(k.poly([o(6.5, 3), o(17.5, 3), o(16.4, 11), o(12, 14.5), o(7.6, 11)]));
        s([o(6.5, 5), o(2.6, 5.4), o(4, 9.6), o(8, 10.6)]);
        s([o(17.5, 5), o(21.4, 5.4), o(20, 9.6), o(16, 10.6)]);
        l([o(12, 14), o(12, 19)]);
        l([o(7.5, 20.6), o(16.5, 20.6)]);
      case Glyph.person:
        f(k.oval(o(12, 7.6), 4.7));
        f(k.blob([o(3, 21.5), o(5, 15.6), o(12, 13.8), o(19, 15.6), o(21, 21.5)]));
      case Glyph.people:
        f(k.oval(o(8, 8.4), 3.9));
        f(k.blob([o(1, 20.5), o(3, 15.2), o(8, 13.8), o(13, 15.2), o(15, 20.5)]));
        f(k.oval(o(17, 7.4), 3.2));
        f(k.blob([o(16.6, 19), o(15.4, 13.4), o(18, 12), o(21.6, 13.6), o(23, 19)]));
      case Glyph.check:
        l([o(4, 12.5), o(9.8, 18.4), o(20.4, 5.6)]);
      case Glyph.flame:
        f(k.blob([o(12, 1.6), o(17.4, 8), o(20, 14), o(16.8, 20.8), o(12, 22.4), o(7.2, 20.8), o(4, 14), o(8.2, 9.8)]));
      case Glyph.tv:
        outline(r(2.4, 7, 19.2, 13), 3);
        l([o(7.4, 2.2), o(12, 7), o(16.6, 2.2)]);
        k.dot(o(9, 13.4), 1.7, color);
        k.dot(o(15, 13.4), 1.7, color);
      case Glyph.gavel:
        canvas.save();
        canvas.translate(11, 9);
        canvas.rotate(-.7);
        f(k.box(r(-7, -4, 14, 8), 2));
        l([o(0, 4), o(0, 16)]);
        canvas.restore();
        l([o(3, 21.6), o(13, 21.6)]);
      case Glyph.bolt:
        f(k.poly([o(13.8, 1.6), o(4.2, 13.4), o(10.8, 13.4), o(9, 22.4), o(19.8, 9.6), o(12.8, 9.6)]));
      case Glyph.flag:
        l([o(5, 2.5), o(5, 21.8)]);
        f(k.blob([o(5, 3.5), o(12, 3), o(20.5, 4.5), o(18, 9), o(20.5, 13.6), o(12, 13), o(5, 14)]));
      case Glyph.download:
        l([o(12, 2.6), o(12, 15)]);
        l([o(6.4, 9.8), o(12, 15.4), o(17.6, 9.8)]);
        l([o(3.4, 16), o(3.4, 21), o(20.6, 21), o(20.6, 16)]);
      case Glyph.refresh:
        s([o(19.6, 8), o(15.6, 4.2), o(10, 3.6), o(5, 7), o(3.6, 12.4), o(6, 18), o(12, 20.6), o(18, 18), o(20, 14)]);
        l([o(20.6, 2.6), o(20, 8.6), o(14.2, 8.4)]);
      case Glyph.hand:
        f(k.box(r(5, 10, 14, 12), 5));
        for (final (x, y) in [(6.4, 5.2), (10.2, 3.0), (14.0, 3.4), (17.6, 5.8)]) {
          l([o(x, y), o(x, 13)]);
        }
      case Glyph.dice:
        outline(r(3, 3, 18, 18), 4);
        for (final p in [o(8, 8), o(16, 8), o(12, 12), o(8, 16), o(16, 16)]) {
          k.dot(p, 1.7, color);
        }
      case Glyph.film:
        outline(r(2.4, 5, 13.6, 14), 3);
        f(k.poly([o(16.8, 11), o(22, 7), o(22, 17), o(16.8, 13)]));
      case Glyph.image:
        outline(r(2.4, 4, 19.2, 16), 3);
        k.dot(o(8, 9.4), 1.9, color);
        l([o(4.6, 17.8), o(10.4, 12.8), o(13, 15), o(16.4, 10.8), o(20, 16)]);
      case Glyph.phone:
        outline(r(6, 2, 12, 20), 3);
        l([o(10.6, 18.4), o(13.4, 18.4)]);
      case Glyph.heart:
        f(k.blob([o(12, 21), o(3.4, 13), o(3, 6.6), o(7.8, 3.8), o(12, 7.2), o(16.2, 3.8), o(21, 6.6), o(20.6, 13)]));
      case Glyph.mail:
        outline(r(2.4, 5, 19.2, 14), 3);
        l([o(3.4, 6.6), o(12, 13.4), o(20.6, 6.6)]);
    }
  }
}
