import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/lamps.dart';
import 'theme.dart';

/// The colours of real dashboard lamps, on their dark plate.
Color lampColor(LampLight light) => switch (light) {
  LampLight.red => const Color(0xFFFF5A5F),
  LampLight.amber => const Color(0xFFFFB62E),
  LampLight.green => const Color(0xFF3DDC97),
  LampLight.blue => const Color(0xFF5CA8FF),
};

/// A lamp the way it looks in the car: a dark plate, the sign, and its light around it.
/// [lit] goes from 0 (switched off) to 1.
class LampPlate extends StatelessWidget {
  const LampPlate(this.lamp, {super.key, this.size = 64, this.lit = 1, this.radius});
  final Lamp lamp;
  final double size;
  final double lit;
  final double? radius;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _PlatePainter(lamp.id, lampColor(lamp.light), lit, radius ?? size * .28, context.palette.dark),
    ),
  );
}

class _PlatePainter extends CustomPainter {
  const _PlatePainter(this.id, this.color, this.lit, this.radius, this.dark);
  final String id;
  final Color color;
  final double lit;
  final double radius;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.drawRRect(
      shape,
      Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF1B1D23), Color(0xFF0B0C10)]).createShader(rect),
    );
    if (lit > 0) {
      canvas.drawRRect(
        shape,
        Paint()..shader = RadialGradient(colors: [color.withValues(alpha: .34 * lit), color.withValues(alpha: 0)], stops: const [0, .95]).createShader(rect),
      );
    }
    canvas.drawRRect(
      shape.deflate(.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = dark ? const Color(0x2EFFFFFF) : const Color(0x33000000),
    );
    final inner = size.width * .64;
    canvas
      ..save()
      ..translate((size.width - inner) / 2, (size.height - inner) / 2)
      ..scale(inner / 48);
    _Pen(canvas, Color.lerp(const Color(0xFF3A3D47), color, lit)!).draw(id);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlatePainter old) => old.id != id || old.lit != lit || old.color != color || old.dark != dark;
}

/// Names of all drawings, so that a test can see that no lamp is without one.
const lampDrawings = {
  'oil', 'heat', 'cold', 'brake', 'battery', 'airbag', 'belt', 'steering', 'door', 'engine', 'abs', 'skid', 'tyre', 'gearbox', 'fuel', 'pads', 'key', 'glow', 'filter', 'warning', //
  'service', 'bulb', 'washer', 'high', 'low', 'signal', 'fog', 'cruise', 'ready',
};

/// Draws the signs on a field of 48 x 48.
class _Pen {
  _Pen(this.canvas, Color color)
    : _line = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
      _fill = Paint()..color = color;
  final Canvas canvas;
  final Paint _line;
  final Paint _fill;

  void line(double x1, double y1, double x2, double y2) => canvas.drawLine(Offset(x1, y1), Offset(x2, y2), _line);

  void ring(double x, double y, double r) => canvas.drawCircle(Offset(x, y), r, _line);

  void dot(double x, double y, [double r = 2]) => canvas.drawCircle(Offset(x, y), r, _fill);

  void arc(double x, double y, double r, double from, double sweep) =>
      canvas.drawArc(Rect.fromCircle(center: Offset(x, y), radius: r), from * math.pi / 180, sweep * math.pi / 180, false, _line);

  void box(double l, double t, double r, double b, [double corner = 2]) => canvas.drawRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(corner)), _line);

  Path _through(List<double> at, bool close) {
    final path = Path()..moveTo(at[0], at[1]);
    for (var i = 2; i < at.length; i += 2) {
      path.lineTo(at[i], at[i + 1]);
    }
    return close ? (path..close()) : path;
  }

  void lines(List<double> at, {bool close = false}) => canvas.drawPath(_through(at, close), _line);

  void solid(List<double> at) => canvas.drawPath(_through(at, true), _fill);

  void path(Path p) => canvas.drawPath(p, _line);

  void word(String text, double size) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: mono, fontWeight: FontWeight.w600, fontSize: size, height: 1, color: _line.color)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter
      ..paint(canvas, Offset(24 - painter.width / 2, 24 - painter.height / 2))
      ..dispose();
  }

  /// "!" from [top] to [bottom]
  void alert(double x, double top, double bottom) {
    line(x, top, x, bottom - 6.5);
    dot(x, bottom - 1);
  }

  void waves(double from, double to, double y) {
    final p = Path()..moveTo(from, y);
    const step = 6.0;
    var up = true;
    for (var x = from; x + step <= to + .1; x += step) {
      p.quadraticBezierTo(x + step / 2, y + (up ? -4 : 4), x + step, y);
      up = !up;
    }
    path(p);
  }

  void _thermometer() {
    lines([21, 27, 21, 9, 27, 9, 27, 27]);
    ring(24, 31, 5);
    dot(24, 31, 3.4);
    line(24, 27, 24, 17);
    line(31, 11, 35, 11);
    line(31, 17.5, 35, 17.5);
    line(31, 24, 35, 24);
    waves(4, 16, 32);
    waves(32, 44, 32);
    waves(9, 39, 42);
  }

  /// A headlamp that shines to the left.
  void _headlamp() => path(
    Path()
      ..moveTo(26, 11)
      ..cubicTo(46, 11, 46, 37, 26, 37)
      ..cubicTo(21, 30, 21, 18, 26, 11)
      ..close(),
  );

  void _circleWithSides() {
    ring(24, 24, 11.5);
    arc(24, 24, 18.5, 138, 84);
    arc(24, 24, 18.5, -42, 84);
  }

  void draw(String id) {
    switch (id) {
      case 'oil':
        lines([13, 21, 27, 21, 32, 26, 43, 17.5, 34, 35, 13, 35], close: true);
        lines([13, 23, 5, 20, 5, 26, 13, 31]);
        line(16, 15.5, 24, 15.5);
        line(20, 15.5, 20, 21);
        solid([43.5, 24, 41, 30, 46, 30]);
        dot(43.5, 30.6, 2.6);
      case 'heat' || 'cold':
        _thermometer();
      case 'brake':
        _circleWithSides();
        alert(24, 17.5, 31.5);
      case 'pads':
        ring(24, 24, 11.5);
        for (final from in const [134.0, 164.0, 194.0, -46.0, -16.0, 14.0]) {
          arc(24, 24, 18.5, from + 6, 20);
        }
      case 'battery':
        box(6, 16, 42, 38, 3);
        lines([11, 15.5, 11, 11, 18, 11, 18, 15.5]);
        lines([30, 15.5, 30, 11, 37, 11, 37, 15.5]);
        line(12, 26, 19, 26);
        line(29, 26, 36, 26);
        line(32.5, 22.5, 32.5, 29.5);
      case 'airbag':
        dot(15, 10, 4.6);
        lines([14, 19, 17, 32, 28, 32, 33, 42]);
        line(14.5, 20, 23, 27);
        ring(33, 20, 8);
      case 'belt':
        ring(24, 10.5, 5);
        lines([12, 42, 12, 29, 17, 21, 31, 21, 36, 29, 36, 42]);
        line(31, 21.5, 14, 39);
        line(12, 39, 36, 39);
      case 'steering':
        ring(18, 24, 13);
        dot(18, 24, 4);
        line(5.5, 22, 14, 23);
        line(22, 23, 30.5, 22);
        line(18, 28, 18, 36.5);
        alert(41, 13, 35);
      case 'door':
        box(16, 5, 32, 43, 6);
        line(16, 19, 6, 27);
        line(32, 19, 42, 27);
        line(20, 15, 28, 15);
        line(20, 35, 28, 35);
      case 'engine':
        lines([14, 20, 18, 16, 29, 16, 33, 21, 37, 21, 37, 18, 43, 18, 43, 36, 37, 36, 37, 33, 34, 33, 30, 38, 20, 38, 16, 33, 14, 33], close: true);
        line(7, 20.5, 7, 33.5);
        line(7, 27, 14, 27);
        line(17.5, 10, 29.5, 10);
        line(23.5, 10, 23.5, 16);
      case 'abs':
        _circleWithSides();
        word('ABS', 9.4);
      case 'skid':
        lines([14, 14, 17, 6.5, 31, 6.5, 34, 14]);
        box(10, 14, 38, 24, 3);
        line(14.5, 24.5, 14.5, 27.5);
        line(33.5, 24.5, 33.5, 27.5);
        for (final x in const [13.0, 32.0]) {
          path(
            Path()
              ..moveTo(x, 32)
              ..cubicTo(x + 8, 35, x - 5, 39, x + 3, 43),
          );
        }
      case 'tyre':
        path(
          Path()
            ..moveTo(14, 6)
            ..cubicTo(17, 13, 6, 16, 6, 25)
            ..cubicTo(6, 31, 9, 34, 12, 38)
            ..lineTo(36, 38)
            ..cubicTo(39, 34, 42, 31, 42, 25)
            ..cubicTo(42, 16, 31, 13, 34, 6),
        );
        for (final x in const [13.0, 20.3, 27.6, 35.0]) {
          line(x, 38, x, 42);
        }
        alert(24, 13, 32);
      case 'gearbox':
        ring(24, 24, 13);
        for (var i = 0; i < 8; i++) {
          final a = (i + .5) * math.pi / 4;
          line(24 + 14 * math.cos(a), 24 + 14 * math.sin(a), 24 + 19 * math.cos(a), 24 + 19 * math.sin(a));
        }
        alert(24, 17, 32);
      case 'fuel':
        box(9, 7, 27, 41, 3);
        box(14, 12, 22, 20, 1);
        line(5, 41, 31, 41);
        path(
          Path()
            ..moveTo(27, 25)
            ..lineTo(30, 25)
            ..quadraticBezierTo(33, 25, 33, 28)
            ..lineTo(33, 33)
            ..quadraticBezierTo(33, 37, 36.5, 37)
            ..quadraticBezierTo(40, 37, 40, 33)
            ..lineTo(40, 18)
            ..lineTo(33, 11),
        );
      case 'key':
        ring(14, 24, 8.5);
        dot(12, 24, 2.6);
        line(22.5, 24, 43, 24);
        line(35, 24, 35, 31);
        line(42, 24, 42, 30);
      case 'glow':
        final p = Path()
          ..moveTo(4, 33)
          ..lineTo(10, 33);
        for (final x in const [10.0, 18.5, 27.0]) {
          p
            ..cubicTo(x + 10, 33, x + 10, 14, x + 4.5, 14)
            ..cubicTo(x - 1, 14, x - 1, 33, x + 8.5, 33);
        }
        path(p..lineTo(44, 33));
      case 'filter':
        box(11, 13, 37, 35, 4);
        line(3, 24, 11, 24);
        line(37, 24, 45, 24);
        for (final (x, y) in const [(18.0, 20.0), (24.0, 20.0), (30.0, 20.0), (18.0, 28.0), (24.0, 28.0), (30.0, 28.0)]) {
          dot(x, y, 2);
        }
      case 'warning':
        lines([24, 7, 43, 40, 5, 40], close: true);
        alert(24, 19, 35.5);
      case 'service':
        arc(32, 16, 8, -7, 284);
        _line.strokeWidth = 7;
        line(24.5, 23.5, 10.5, 37.5);
        _line.strokeWidth = 3;
      case 'bulb':
        arc(24, 19, 11.5, 118, 304);
        lines([18.6, 29.5, 19, 34, 29, 34, 29.4, 29.5]);
        line(20.5, 40, 27.5, 40);
        alert(24, 13, 26);
      case 'washer':
        path(
          Path()
            ..moveTo(5, 21)
            ..quadraticBezierTo(24, 9, 43, 21)
            ..lineTo(37, 38)
            ..lineTo(11, 38)
            ..close(),
        );
        line(24, 31, 24, 20);
        path(
          Path()
            ..moveTo(16, 27)
            ..quadraticBezierTo(17, 20.5, 24, 20)
            ..quadraticBezierTo(31, 20.5, 32, 27),
        );
      case 'high':
        _headlamp();
        for (final y in const [12.0, 18.0, 24.0, 30.0, 36.0]) {
          line(5, y, 16.5, y);
        }
      case 'low':
        _headlamp();
        for (final y in const [11.0, 17.0, 23.0, 29.0, 35.0]) {
          line(5, y + 4, 16.5, y);
        }
      case 'fog':
        _headlamp();
        for (final y in const [13.0, 23.0, 33.0]) {
          line(4, y + 4, 17, y);
        }
        path(
          Path()
            ..moveTo(12, 8)
            ..quadraticBezierTo(6, 13, 11, 19)
            ..quadraticBezierTo(15, 25, 10, 31)
            ..quadraticBezierTo(7, 36, 11, 42),
        );
      case 'signal':
        solid([3, 24, 14, 12.5, 14, 19, 21.5, 19, 21.5, 29, 14, 29, 14, 35.5]);
        solid([45, 24, 34, 12.5, 34, 19, 26.5, 19, 26.5, 29, 34, 29, 34, 35.5]);
      case 'cruise':
        arc(24, 28, 17, 158, 224);
        dot(24, 28, 3);
        line(24, 28, 32, 19);
        line(11, 28, 13, 28);
        line(35, 28, 37, 28);
        line(24, 15, 24, 17);
        solid([40, 5, 45, 13, 36, 12]);
      case 'ready':
        word('READY', 15);
    }
  }
}
