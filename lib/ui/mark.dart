import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// The sign of the app: the check-engine lamp as a neon tube, with a pulse running through it.
/// The opening animation, the app icon (tool/icon) and the waiting screens all draw it from here.
abstract final class Mark {
  /// side of the square it is designed in
  static const box = 512.0;
  static const night = Color(0xFF0A0B19);
  static const nightCentre = Color(0xFF16132F);
  static const _inside = Color(0xFF0D0D22);
  static const _tube = [Color(0xFF38B8EF), Color(0xFF6A80F3), Color(0xFF8B5CF5), Color(0xFFA962E3), Color(0xFFDB6CC5)];

  static Path _round(List<Offset> points, double radius) {
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final here = points[i];
      final before = points[(i + points.length - 1) % points.length], after = points[(i + 1) % points.length];
      Offset toward(Offset other) {
        final way = other - here;
        final reach = radius < way.distance / 2 ? radius : way.distance / 2;
        return here + way / way.distance * reach;
      }

      final start = toward(before), end = toward(after);
      i == 0 ? path.moveTo(start.dx, start.dy) : path.lineTo(start.dx, start.dy);
      path.quadraticBezierTo(here.dx, here.dy, end.dx, end.dy);
    }
    return path..close();
  }

  static Path _line(List<Offset> points) => Path()..addPolygon(points, false);

  static final _body = _round(const [
    Offset(190, 180), Offset(316, 180), Offset(348, 214), Offset(348, 246), Offset(376, 246), Offset(376, 214), Offset(414, 214), //
    Offset(414, 358), Offset(376, 358), Offset(376, 326), Offset(348, 326), Offset(348, 378), Offset(230, 378), Offset(194, 344), Offset(150, 344), Offset(150, 218),
  ], 12);

  /// oil cap, its neck, the fan and its shaft
  static final _parts = [
    _line(const [Offset(253, 180), Offset(253, 134)]),
    _line(const [Offset(184, 134), Offset(322, 134)]),
    _line(const [Offset(150, 282), Offset(98, 282)]),
    _line(const [Offset(98, 226), Offset(98, 338)]),
  ];
  static final _pulse = _line(const [Offset(182, 282), Offset(212, 282), Offset(230, 236), Offset(256, 330), Offset(278, 254), Offset(291, 282), Offset(318, 282)]);
  static final _pulseLength = _pulse.computeMetrics().fold(0.0, (n, m) => n + m.length);

  static Path _cut(Path path, double from, double to) {
    final out = Path();
    for (final m in path.computeMetrics()) {
      out.addPath(m.extractPath(m.length * from.clamp(0, 1), m.length * to.clamp(0, 1)), Offset.zero);
    }
    return out;
  }

  /// Every argument runs from 0 to 1. [spark] moves a bright point along the pulse, null for none.
  static void paint(Canvas canvas, Rect rect, {double outline = 1, double fill = 1, double parts = 1, double pulse = 1, double glow = 1, double? spark, double stroke = 15}) {
    canvas
      ..save()
      ..translate(rect.left, rect.top)
      ..scale(rect.width / box);
    final colours = ui.Gradient.linear(const Offset(120, 130), const Offset(400, 390), _tube, const [0, .3, .5, .7, 1]);
    Paint pen(double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (fill > 0) canvas.drawPath(_body, Paint()..color = _inside.withValues(alpha: .92 * fill));
    final tubes = Path();
    if (outline > 0) tubes.addPath(outline < 1 ? _cut(_body, 0, outline) : _body, Offset.zero);
    for (final (i, p) in _parts.indexed) {
      final own = (parts * (_parts.length + 1.5) - i).clamp(0, 2.5) / 2.5;
      if (own > 0) tubes.addPath(own < 1 ? _cut(p, 0, own) : p, Offset.zero);
    }
    final beat = pulse <= 0 ? null : (pulse < 1 ? _cut(_pulse, 0, pulse) : _pulse);
    if (glow > 0) {
      // the light: both strokes on one layer, blurred once
      canvas.saveLayer(
        const Rect.fromLTWH(0, 0, box, box).inflate(stroke * 5),
        Paint()
          ..color = Color.fromRGBO(0, 0, 0, .85 * glow)
          ..imageFilter = ui.ImageFilter.blur(sigmaX: stroke * 1.3, sigmaY: stroke * 1.3, tileMode: TileMode.decal),
      );
      canvas.drawPath(tubes, pen(stroke * 1.5)..shader = colours);
      if (beat != null) canvas.drawPath(beat, pen(stroke * 1.3)..color = const Color(0xFF22D3EE));
      canvas.restore();
    }
    canvas.drawPath(tubes, pen(stroke)..shader = colours);
    if (beat != null) canvas.drawPath(beat, pen(stroke * .86)..color = const Color(0xFFE8FBFF));
    final head = spark ?? (pulse > 0 && pulse < 1 ? pulse : null);
    if (head != null) {
      final metric = _pulse.computeMetrics().first;
      final at = metric.getTangentForOffset(_pulseLength * head.clamp(0, 1))!.position;
      canvas
        ..drawCircle(
          at,
          stroke * 1.7,
          Paint()
            ..color = const Color(0xCC67E8F9)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, stroke * .9),
        )
        ..drawCircle(at, stroke * .62, Paint()..color = Colors.white);
    }
    canvas.restore();
  }

  /// The dark ground behind the sign.
  static void ground(Canvas canvas, Rect rect, [double light = 1]) {
    canvas.drawRect(rect, Paint()..color = night);
    if (light <= 0) return;
    final centre = Offset(rect.left + rect.width * .5, rect.top + rect.height * .46);
    final ellipse = Matrix4.translationValues(centre.dx, centre.dy, 0)..multiply(Matrix4.diagonal3Values(rect.width * .7, rect.height * .45, 1));
    canvas.drawRect(rect, Paint()..shader = ui.Gradient.radial(Offset.zero, 1, [nightCentre.withValues(alpha: light), nightCentre.withValues(alpha: 0)], const [0, .72], TileMode.clamp, ellipse.storage));
  }
}

/// The finished sign, for places that only show it.
class MarkPicture extends StatelessWidget {
  const MarkPicture({super.key, this.size = 96});
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: const _MarkPainter());
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) => Mark.paint(canvas, Offset.zero & size);

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}
