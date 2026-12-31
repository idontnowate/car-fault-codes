import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../car/fails.dart';

/// What the fault looks like, drawn over the picture of the car: pulses on the wire, sparks, drops, heat.
/// Everything here is a handful of lines, so it can move all the time while the car itself stands still.
class Signs {
  Signs(this.canvas, this.size, this.t, {required this.dark, required this.at, required this.radius});
  final Canvas canvas;
  final Size size;

  /// seconds
  final double t;
  final bool dark;

  /// the piece on the screen
  final Offset at;
  final double radius;

  Color get _bad => dark ? const Color(0xFFFF5A3C) : const Color(0xFFE03A1C);
  Color get _good => dark ? const Color(0xFF4ADE9C) : const Color(0xFF0B9B66);
  Color get _dim => dark ? const Color(0x66C4D4EA) : const Color(0x70465468);
  Color get _air => colourOf(Medium.air, dark);
  Color get _fuel => colourOf(Medium.fuel, dark);

  Paint _pen(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;

  /// the same number every time for the same question, between 0 and 1
  static double _dice(int n) => (math.sin(n * 127.1 + 11.7) * 43758.5453) % 1;

  /// Light behind the piece, so it is found even when it is small.
  void halo([double strength = 1]) {
    final r = math.max(26.0, radius * 1.9) * (1 + .10 * math.sin(t * 3.2));
    canvas.drawCircle(at, r, Paint()..shader = ui.Gradient.radial(at, r, [_bad.withValues(alpha: (dark ? .42 : .30) * strength), _bad.withValues(alpha: 0)]));
  }

  void _dot(Offset p, double r, Color c, [double alpha = 1]) {
    canvas
      ..drawCircle(p, r * 2.4, Paint()..color = c.withValues(alpha: .22 * alpha))
      ..drawCircle(p, r, Paint()..color = c.withValues(alpha: alpha));
  }

  /// A small flash of lightning.
  void _sparks(Offset p, int seed, {double size = 11, Color? color}) {
    final beat = (t * 9).floor();
    for (var i = 0; i < 6; i++) {
      final a = _dice(beat * 7 + i + seed) * 2 * math.pi, l = size * (.35 + .65 * _dice(beat * 13 + i * 3 + seed));
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(p + d * (l * .35), p + d * l, _pen(color ?? const Color(0xFFFFD166), 1.6));
    }
    canvas.drawCircle(p, 2.6, Paint()..color = Colors.white);
  }

  /// The way of the signal: [wire] runs from the control unit to the piece.
  void signal(Fail fail, List<Offset> wire) {
    final way = _Way(wire, Offset.zero & size, at, radius);
    if (way.length < 30) return;
    final mid = math.min(way.length * .5, 74.0); // how far from the piece the trouble is
    void line(double from, double to, Color c, double w, {bool dashed = false}) => way.draw(canvas, from, to, _pen(c, w), dashed: dashed);
    void pulses(double from, double to, Color c, {double gap = 34, double speed = 62, double r = 2.8, bool Function(int n)? keep}) {
      // from the far end towards the piece
      final shift = t * speed, first = (shift / gap).floor();
      for (var k = 0; ; k++) {
        final s = from - (shift % gap) - k * gap + gap;
        if (s < to) break;
        if (s > from || keep != null && !keep(first - k)) continue;
        _dot(way.at(s), r, c, math.min(1, math.min((from - s) / 16, 1)));
      }
    }

    final far = way.length;
    switch (fail) {
      case Fail.cut:
        line(far, mid + 8, _good, 2.2);
        line(mid - 8, 0, _dim, 2, dashed: true);
        pulses(far, mid + 8, _good);
        if (t % 1.5 < .9) _sparks(way.at(mid), 3);
        for (final s in [mid + 8, mid - 8]) {
          canvas.drawCircle(way.at(s), 3.2, Paint()..color = _bad);
        }
      case Fail.flat:
        line(far, 0, _dim, 2.4);
        // one weak question, and nothing changes at the other end
        final s = far * (1 - t * .4 % 1);
        _dot(way.at(s), 2.6, _good, math.min(1, s / far * 1.6) * .8);
      case Fail.ground || Fail.short || Fail.isolation:
        line(far, mid, fail == Fail.isolation ? const Color(0xFFFF9A2E) : _good, 2.2);
        line(mid, 0, _dim, 2, dashed: true);
        pulses(far, mid, _good);
        final p = way.at(mid), foot = p + const Offset(0, 40);
        canvas.drawLine(p, foot, _pen(_bad, 2.4));
        for (var i = 0; i < 3; i++) {
          canvas.drawLine(foot + Offset(-11 + i * 4.0, i * 5.0), foot + Offset(11 - i * 4.0, i * 5.0), _pen(_bad, 2.2));
        }
        final drop = t * 1.7 % 1;
        _dot(p + Offset(0, 40 * drop), 3, _bad, 1 - drop * .4);
        _sparks(p, 5, size: fail == Fail.short ? 15 : 9);
      case Fail.power || Fail.load:
        line(far, 0, _bad.withValues(alpha: .35), 7);
        line(far, 0, _bad, 2.4);
        pulses(far, 0, const Color(0xFFFFD166), gap: 19, speed: 120, r: 3);
        final p = way.at(mid);
        final bolt = Path()
          ..moveTo(p.dx + 4, p.dy - 34)
          ..lineTo(p.dx - 7, p.dy - 17)
          ..lineTo(p.dx, p.dy - 17)
          ..lineTo(p.dx - 4, p.dy - 4)
          ..lineTo(p.dx + 8, p.dy - 22)
          ..lineTo(p.dx + 1, p.dy - 22)
          ..close();
        canvas.drawPath(bolt, Paint()..color = const Color(0xFFFFD166).withValues(alpha: .6 + .4 * math.sin(t * 9)));
      case Fail.wire:
        line(far, mid, _good, 2.2);
        line(mid, 0, _good.withValues(alpha: .35), 2.2, dashed: true);
        pulses(far, mid, _good);
        pulses(mid, 0, _good, keep: (n) => n % 3 == 0);
        final p = way.at(mid);
        canvas.drawCircle(p, 8 + 2 * math.sin(t * 5), _pen(_bad, 2.2));
        if (t % 2 > 1.1) _sparks(p, 9, size: 10);
      case Fail.noise || Fail.bus:
        line(far, mid + 22, _good, 2.2);
        final path = Path();
        final beat = (t * 14).floor();
        for (var s = mid + 22; s >= mid - 22; s -= 4) {
          final p = way.at(s), side = way.side(s) * ((_dice(beat + s.round()) - .5) * 15);
          s == mid + 22 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx + side.dx, p.dy + side.dy);
        }
        canvas.drawPath(path, _pen(_bad, 2.2));
        line(mid - 22, 0, _good.withValues(alpha: .5), 2.2);
        pulses(far, mid + 22, _good);
        pulses(mid - 22, 0, _good, keep: (n) => _dice(n * 3) > .55);
      case Fail.silent:
        line(far, 0, _dim, 2, dashed: true);
        // a question goes out, and no answer comes back
        final step = t * .55 % 1;
        _letter(way.at(far * (1 - math.min(1, step * 1.5))), _good, step > .72 ? 1 - (step - .72) / .28 : 1);
      case Fail.wrong:
        line(far, 0, _good.withValues(alpha: .6), 2.2);
        // the answer comes back, but there is something wrong in it
        final step = t * .42 % 1;
        if (step < .45) {
          _letter(way.at(far * (1 - step / .45)), _good, 1);
        } else {
          final s = (step - .45) / .55, p = way.at(far * s) + way.side(far * s) * (math.sin(t * 38) * 1.8);
          _letter(p, _bad, 1);
          canvas
            ..drawLine(p + const Offset(-3, -15), p + const Offset(3, -9), _pen(_bad, 2))
            ..drawLine(p + const Offset(3, -15), p + const Offset(-3, -9), _pen(_bad, 2));
        }
      default:
        line(far, 0, _good.withValues(alpha: .85), 2.2);
        pulses(far, 0, _good);
    }
  }

  /// A message on the network.
  void _letter(Offset p, Color c, double alpha) {
    final edge = _pen(Colors.white.withValues(alpha: .8 * alpha), 1.3);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 17, height: 12), const Radius.circular(3)), Paint()..color = c.withValues(alpha: alpha))
      ..drawLine(p + const Offset(-7, -4.5), p + const Offset(0, 1), edge)
      ..drawLine(p + const Offset(7, -4.5), p + const Offset(0, 1), edge);
  }

  /// A thermometer beside the piece, filled up to [level], with the healthy part marked.
  void _thermometer(double r, double level, Color c) {
    final x = math.min(at.dx + r + 22, size.width - 16), foot = Offset(x, at.dy + 26);
    const h = 58.0;
    canvas
      ..drawLine(foot, foot - const Offset(0, h), _pen(dark ? const Color(0xFF39404E) : const Color(0xFFD5DAE3), 11))
      ..drawCircle(foot, 9, Paint()..color = c)
      ..drawLine(foot, foot - Offset(0, h * level), _pen(c, 6))
      ..drawLine(foot + const Offset(10, -h * .56), foot + const Offset(10, -h * .80), _pen(_good, 3.4));
  }

  /// What happens at the piece itself.
  void around(Fail fail, {Medium medium = Medium.air, List<(Offset, bool)> cylinders = const []}) {
    final r = math.max(24.0, radius * 1.25);
    void ring(double from, double sweep, Color c, double w, [double grow = 0]) => canvas.drawArc(Rect.fromCircle(center: at, radius: r + grow), from, sweep, false, _pen(c, w));
    switch (fail) {
      case Fail.value || Fail.under || Fail.over || Fail.differ || Fail.calib || Fail.worn:
        // a gauge with its healthy part, and a needle that is somewhere else
        const start = .75 * math.pi, all = 1.5 * math.pi;
        void needle(double v, Color c) {
          final a = start + all * v, d = Offset(math.cos(a), math.sin(a));
          ring(a - .10, .20, c, 9, 8);
          canvas.drawLine(at + d * (r - 4), at + d * (r + 17), _pen(c, 2.6));
        }

        ring(start, all, _dim, 4, 8);
        fail == Fail.calib ? ring(start + all * .5 - .05, .10, _good, 12, 8) : ring(start + all * .34, all * .32, _good, 4, 8);
        if (fail == Fail.differ) needle(.5 + .03 * math.sin(t * 1.7), _good);
        needle(
          switch (fail) {
            Fail.under || Fail.worn => .14 + .03 * math.sin(t * 2),
            Fail.over => .90 + .03 * math.sin(t * 2),
            Fail.differ => .82 + .03 * math.sin(t * 1.7),
            Fail.calib => .66 + .07 * math.sin(t * 1.6),
            _ => .5 + .46 * math.sin(t * 2.3) * math.sin(t * .9).sign,
          },
          _bad,
        );
      case Fail.lean || Fail.rich:
        // air and fuel on their way in, in the wrong proportion
        for (var i = 0; i < 20; i++) {
          final life = (t * .5 + i / 20) % 1, fuel = fail == Fail.lean ? i % 7 == 0 : i % 3 != 0;
          final a = math.pi + (_dice(i) - .5) * 1.5, far = (r + 66) * (1 - life) + 5;
          _dot(at + Offset(math.cos(a), math.sin(a)) * far, 3.2, fuel ? _fuel : _air, math.min(1, life * 5) * math.min(1, (1 - life) * 4));
        }
      case Fail.flat:
        ring(0, 2 * math.pi, _dim, 2.4, 8);
        ring(-math.pi / 2, .02, _bad.withValues(alpha: .5 + .5 * math.sin(t * 2.4)), 9, 8);
      case Fail.slow:
        const turn = 2 * math.pi;
        final a = t * 2.2;
        ring(a, turn * .28, _good, 3.4, 12);
        ring(a - 1.5, turn * .28, _bad, 3.4, 4);
      case Fail.stuck || Fail.mech:
        // it wants to turn and falls back
        final step = t * 1.3 % 1, push = step < .55 ? math.sin(step / .55 * math.pi) * .42 : 0.0, shake = step < .55 ? math.sin(t * 60) * .025 : 0.0;
        ring(-math.pi / 2 - .55, 1.1, _dim, 4, 9);
        for (final s in [-.62, .62]) {
          final a = -math.pi / 2 + s, d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(at + d * (r + 2), at + d * (r + 16), _pen(_bad, 3.4));
        }
        final a = -math.pi / 2 + push + shake, d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(at + d * (r * .55), at + d * (r + 11), _pen(_good, 3.4));
      case Fail.leak:
        final liquid = const {Medium.fuel, Medium.water, Medium.oil}.contains(medium), c = colourOf(medium, dark);
        for (var i = 0; i < 16; i++) {
          final life = (t * (liquid ? .85 : .5) + _dice(i)) % 1, side = _dice(i + 40) - .5;
          if (liquid) {
            final p = at + Offset(side * r * 1.1 + side * 26 * life, r * .35 + 78 * life * life + 8 * life);
            canvas.drawOval(Rect.fromCenter(center: p, width: 4.4, height: 7.5), Paint()..color = c.withValues(alpha: 1 - life * .8));
          } else {
            final p = at + Offset((side * 1.4 + .35) * 84 * life, -r * .2 - (28 + 46 * _dice(i + 90)) * life);
            canvas.drawCircle(p, 4 + 13 * life, Paint()..color = c.withValues(alpha: .34 * (1 - life)));
          }
        }
      case Fail.block:
        final c = colourOf(medium, dark);
        for (var i = 0; i < 13; i++) {
          // most of it stops in front of the piece, a little comes through
          final life = (t * .42 + i / 13) % 1, through = i % 5 == 0, stop = -r - 2 - (i % 4) * 9.0;
          final x = through ? -110 + 220 * life : math.min(stop, -120 + 175 * life);
          final y = (_dice(i) - .5) * (through ? 8 : 26) + math.sin(t * 5 + i) * 1.4;
          canvas.drawCircle(at + Offset(x, y), 4.2, Paint()..color = c.withValues(alpha: through ? .5 * (1 - (x / 110).abs()) + .2 : math.min(1, life * 4) * (life > .92 ? (1 - life) / .08 : 1)));
        }
        canvas.drawLine(at + Offset(-r + 4, -18), at + Offset(-r + 4, 18), _pen(_bad, 3.6));
      case Fail.flood:
        final c = colourOf(medium, dark);
        for (var i = 0; i < 26; i++) {
          final life = (t * 1.15 + _dice(i)) % 1;
          canvas.drawCircle(at + Offset(-118 + 236 * life, (_dice(i + 50) - .5) * (20 + 34 * life)), 4, Paint()..color = c.withValues(alpha: .85 * math.min(1, math.min(life, 1 - life) * 6)));
        }
      case Fail.cold:
        for (var i = 0; i < 12; i++) {
          final life = (t * .45 + i / 12) % 1, y = (_dice(i) - .5) * 26;
          canvas.drawCircle(at + Offset(-100 + 200 * life, y + math.sin(t * 2 + i) * 2), 3.8, Paint()..color = colourOf(Medium.water, dark).withValues(alpha: .85 * math.min(1, math.min(life, 1 - life) * 6)));
        }
        _thermometer(r, .30 + .03 * math.sin(t * 1.5), const Color(0xFF38A6F8));
      case Fail.heat:
        _thermometer(r, .97, _bad);
        for (var i = 0; i < 5; i++) {
          final x = (i - 2) * math.max(11.0, r * .42), path = Path(), rise = (t * .7 + _dice(i)) % 1;
          for (var k = 0; k <= 12; k++) {
            final y = -r * .5 - 14 - k * 4.4 - rise * 16, w = math.sin(k * .8 - t * 5 + i) * 4.6;
            k == 0 ? path.moveTo(at.dx + x + w, at.dy + y) : path.lineTo(at.dx + x + w, at.dy + y);
          }
          canvas.drawPath(path, _pen(Color.lerp(_bad, const Color(0xFFFFB03A), i / 4)!.withValues(alpha: .9 * (1 - rise)), 3));
        }
      case Fail.misfire || Fail.weak:
        if (cylinders.isEmpty) return _radar(r);
        final beat = t * 3.4, turn = beat.floor() % cylinders.length, part = beat % 1;
        for (final (i, (p, bad)) in cylinders.indexed) {
          final weak = bad && fail == Fail.weak;
          if (i == turn && (!bad || weak)) {
            final s = math.max(18.0, radius * .8) * (.6 + .7 * part) * (weak ? .5 : 1);
            canvas.drawCircle(p, s, Paint()..shader = ui.Gradient.radial(p, s, [const Color(0xFFFFF3C4).withValues(alpha: 1 - part), const Color(0xFFFF9A2E).withValues(alpha: .7 * (1 - part)), const Color(0x00FF9A2E)], const [0, .4, 1]));
          }
          if (weak) {
            // an arrow down
            final c = _pen(_bad, 3.4), o = p + Offset(0, 2 * math.sin(t * 5));
            canvas
              ..drawLine(o - const Offset(0, 12), o + const Offset(0, 9), c)
              ..drawLine(o + const Offset(-7, 2), o + const Offset(0, 9), c)
              ..drawLine(o + const Offset(7, 2), o + const Offset(0, 9), c);
          } else if (bad) {
            final c = _bad.withValues(alpha: i == turn ? 1 : .55), s = i == turn ? 9.0 + 3 * part : 8.0;
            canvas
              ..drawLine(p - Offset(s, s), p + Offset(s, s), _pen(c, 3.4))
              ..drawLine(p + Offset(-s, s), p + Offset(s, -s), _pen(c, 3.4));
          }
        }
      case Fail.knock:
        for (var i = 0; i < 3; i++) {
          final life = (t * 1.5 + i / 3) % 1;
          ring(-.6 + i, 1.2, _bad.withValues(alpha: 1 - life), 3.2, 40 * life);
          ring(math.pi - .6 + i, 1.2, _bad.withValues(alpha: 1 - life), 3.2, 40 * life);
        }
      case Fail.inner:
        for (var i = 0; i < 3; i++) {
          final a = _dice((t * 3).floor() * 5 + i) * 2 * math.pi, d = _dice((t * 3).floor() * 11 + i) * r * .6;
          _sparks(at + Offset(math.cos(a), math.sin(a)) * d, i * 17, size: 10);
        }
        ring(t * 1.2, 1.4, _bad, 2.6, 8);
        ring(t * 1.2 + math.pi, 1.4, _bad, 2.6, 8);
      case Fail.slip:
        for (var i = 0; i < 3; i++) {
          ring(t * 4 + i * 2.094, 1.2, _good, 3.6, 13);
          ring(t * 1.5 + i * 2.094, 1.2, _bad, 3.6, 5);
        }
      case Fail.timing:
        for (final (x, off, c) in [(-1.0, 0.0, _good), (1.0, .55, _bad)]) {
          final p = at + Offset(x * (r + 24), -r - 4);
          canvas.drawCircle(p, 15, _pen(_dim, 2.4));
          final a = -math.pi / 2 + t * 1.1 + off, d = Offset(math.cos(a), math.sin(a));
          canvas.drawLine(p, p + d * 19, _pen(c, 3));
        }
      case Fail.load:
        final beat = .5 + .5 * math.sin(t * 7);
        ring(0, 2 * math.pi, _bad.withValues(alpha: .35 + .6 * beat), 3 + 3 * beat, 8);
      case Fail.silent || Fail.wrong:
        final on = t * 1.1 % 1 < .5;
        for (var i = 0; i < 12; i++) {
          ring(i * math.pi / 6, .24, _bad.withValues(alpha: on ? .95 : .35), 2.6, 7);
        }
      case Fail.cut || Fail.ground || Fail.power || Fail.short || Fail.isolation || Fail.wire || Fail.noise || Fail.bus || Fail.plain:
        _radar(r);
    }
  }

  void _radar(double r) {
    for (var i = 0; i < 2; i++) {
      final life = (t * .55 + i / 2) % 1;
      canvas.drawCircle(at, r + 30 * life, _pen(_bad.withValues(alpha: .75 * (1 - life)), 2));
    }
  }

  static Color colourOf(Medium m, bool dark) => Color(switch (m) {
        Medium.air => dark ? 0xFF7DD3FC : 0xFF0B93D6,
        Medium.exhaust => dark ? 0xFFC2A48E : 0xFF7A5C48,
        Medium.fuel => dark ? 0xFFFFB020 : 0xFFE07F00,
        Medium.vapour => dark ? 0xFFF4C98A : 0xFFC98A2B,
        Medium.water => dark ? 0xFF38BDF8 : 0xFF0A7FD0,
        Medium.oil => dark ? 0xFFE0A030 : 0xFFA86A08,
        Medium.gas => dark ? 0xFFA5E8F0 : 0xFF1C93A5,
      });

  /// Dots that run along a way: air, fuel, water.
  void flow(List<Offset> way, Color c, {double gap = 26, double speed = 46, double r = 2.6}) {
    final w = _Way.whole(way);
    for (var s = t * speed % gap; s < w.length; s += gap) {
      _dot(w.at(w.length - s), r, c, .9);
    }
  }
}

/// A line on the screen, measured from the piece at its end.
class _Way {
  _Way(List<Offset> wire, Rect view, Offset at, double radius) {
    // from the piece back to the edge of the picture
    final room = view.inflate(12);
    var walked = 0.0, last = wire.last;
    for (final p in wire.reversed) {
      walked += (p - last).distance;
      last = p;
      if ((p - at).distance < math.min(radius * .8, 40)) continue;
      if (_points.isNotEmpty) _far.add(_far.last + (p - _points.last).distance);
      if (_points.isEmpty) _far.add(0);
      _points.add(p);
      if (!room.contains(p) || walked > 900) break;
    }
    if (_points.length < 2) {
      _points
        ..clear()
        ..addAll([at, at]);
      _far
        ..clear()
        ..addAll([0, 0]);
    }
  }

  _Way.whole(List<Offset> way) {
    for (final p in way.reversed) {
      _far.add(_points.isEmpty ? 0 : _far.last + (p - _points.last).distance);
      _points.add(p);
    }
  }

  final _points = <Offset>[], _far = <double>[];
  double get length => _far.isEmpty ? 0 : _far.last;

  int _before(double s) {
    var i = 0;
    while (i < _far.length - 2 && _far[i + 1] < s) {
      i++;
    }
    return i;
  }

  Offset at(double s) {
    final i = _before(s), l = _far[i + 1] - _far[i];
    return Offset.lerp(_points[i], _points[i + 1], l == 0 ? 0 : ((s - _far[i]) / l).clamp(0, 1))!;
  }

  Offset side(double s) {
    final i = _before(s), d = _points[i + 1] - _points[i], l = d.distance;
    return l == 0 ? Offset.zero : Offset(-d.dy, d.dx) / l;
  }

  void draw(Canvas canvas, double from, double to, Paint pen, {bool dashed = false}) {
    final a = math.min(from, to), b = math.max(from, to);
    if (dashed) {
      for (var s = a; s < b; s += 9) {
        canvas.drawLine(at(s), at(math.min(b, s + 4.5)), pen);
      }
      return;
    }
    final path = Path()..moveTo(at(a).dx, at(a).dy);
    for (var i = 0; i < _far.length; i++) {
      if (_far[i] > a && _far[i] < b) path.lineTo(_points[i].dx, _points[i].dy);
    }
    path.lineTo(at(b).dx, at(b).dy);
    canvas.drawPath(path, pen);
  }
}

/// The signal of the part as the computer sees it: how it should be, and how it is.
class Trace extends CustomPainter {
  Trace(this.fail, this.clock, {required this.dark}) : super(repaint: clock);
  final Fail fail;
  final ValueNotifier<double> clock;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final t = clock.value, w = size.width, h = size.height;
    final good = dark ? const Color(0xFF4ADE9C) : const Color(0xFF0B9B66), bad = dark ? const Color(0xFFFF5A3C) : const Color(0xFFE03A1C);
    final grid = Paint()
      ..color = dark ? const Color(0x14FFFFFF) : const Color(0x12000000)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      canvas.drawLine(Offset(0, h * i / 4), Offset(w, h * i / 4), grid);
    }
    double normal(double x) => .5 + .24 * math.sin(x * .055);
    double wrong(double x) {
      final beat = (x / 7).floor();
      return switch (fail) {
        Fail.cut || Fail.ground => .06,
        Fail.short => .06 + (Signs._dice(beat) > .86 ? .5 * Signs._dice(beat + 3) : 0),
        Fail.power => .95,
        Fail.flat => .44,
        Fail.wire => Signs._dice((x / 60).floor()) > .5 ? normal(x) : .06,
        Fail.noise => (normal(x) + (Signs._dice(beat) - .5) * .8).clamp(.04, .96),
        Fail.value => (.5 + .5 * math.sin(x * .031) + .12 * math.sin(x * .17)).clamp(.04, .96),
        Fail.under => .17 + .06 * math.sin(x * .055),
        Fail.over => .84 + .06 * math.sin(x * .055),
        Fail.lean => .13 + .03 * math.sin(x * .055),
        Fail.rich => .88 + .03 * math.sin(x * .055),
        Fail.differ => .66 + .13 * math.sin(x * .055 + .9),
        Fail.slow => .5 + .10 * math.sin(x * .055 - 1.3),
        _ => .5,
      };
    }

    void line(double Function(double) value, Color c, double width) {
      final path = Path();
      for (var x = 0.0; x <= w; x += 2.5) {
        final y = h * (1 - value(x + t * 38)) * .92 + h * .04;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width,
      );
    }

    line(normal, good.withValues(alpha: .5), 2);
    line(wrong, bad, 2.4);
  }

  @override
  bool shouldRepaint(Trace old) => old.fail != fail || old.dark != dark;
}
