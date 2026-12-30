import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// How a piece of glass looks: its fill from top to bottom, and the light along its edge.
@immutable
class GlassLook {
  const GlassLook({this.base, required this.top, required this.bottom, required this.rimTop, required this.rimSide, required this.rimBottom, this.rim = 1, this.shadow = const []});

  const GlassLook.flat(Color fill, Color edge) : this(top: fill, bottom: fill, rimTop: edge, rimSide: edge, rimBottom: edge);

  /// painted under the fill, for glass that has to hide what scrolls below it
  final Color? base;
  final Color top;
  final Color bottom;
  final Color rimTop;
  final Color rimSide;
  final Color rimBottom;

  /// width of the edge
  final double rim;
  final List<BoxShadow> shadow;
}

/// Paints a [GlassLook] with round corners, and a coloured light in the left corner when [glow] is given.
class GlassDecoration extends Decoration {
  const GlassDecoration(this.look, {this.radius = 20, this.glow});
  final GlassLook look;

  /// never more than half the shorter side, so a large number makes a pill
  final double radius;
  final Color? glow;

  RRect shape(Rect rect) => RRect.fromRectAndRadius(rect, Radius.circular(math.min(radius, rect.shortestSide / 2)));

  @override
  Path getClipPath(Rect rect, TextDirection textDirection) => Path()..addRRect(shape(rect));

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _GlassPainter(this);

  @override
  bool operator ==(Object other) => other is GlassDecoration && other.look == look && other.radius == radius && other.glow == glow;

  @override
  int get hashCode => Object.hash(look, radius, glow);
}

class _GlassPainter extends BoxPainter {
  _GlassPainter(this.glass);
  final GlassDecoration glass;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final rect = offset & configuration.size!;
    if (rect.isEmpty) return;
    final look = glass.look;
    final shape = glass.shape(rect);
    for (final s in look.shadow) {
      // only outside the shape: it would show through the glass
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rect.inflate(s.blurRadius * 2 + s.offset.distance))
            ..addRRect(shape),
        )
        ..drawRRect(shape.shift(s.offset), s.toPaint())
        ..restore();
    }
    if (look.base case final base?) canvas.drawRRect(shape, Paint()..color = base);
    Shader down(List<Color> colors, List<double> stops) => ui.Gradient.linear(rect.topCenter, rect.bottomCenter, colors, stops);
    canvas.drawRRect(shape, look.top == look.bottom ? (Paint()..color = look.top) : (Paint()..shader = down([look.top, look.bottom], const [0, 1])));
    if (glass.glow case final glow?) {
      final ellipse = Matrix4.translationValues(rect.left + rect.width * .09, rect.top, 0)..multiply(Matrix4.diagonal3Values(rect.width * .7, rect.height * 1.2, 1));
      canvas.drawRRect(shape, Paint()..shader = ui.Gradient.radial(Offset.zero, 1, [glow, glow.withValues(alpha: 0)], const [0, .72], TileMode.clamp, ellipse.storage));
    }
    if (look.rim > 0) {
      final turn = (shape.tlRadiusY / rect.height).clamp(0.0, .5);
      canvas.drawDRRect(shape, shape.deflate(look.rim), Paint()..shader = down([look.rimTop, look.rimSide, look.rimSide, look.rimBottom], [0, turn, 1 - turn, 1]));
    }
  }
}

/// Edge of a text field: the same light as the glass, and a soft ring while it is in use.
class GlassInputBorder extends InputBorder {
  const GlassInputBorder(this.look, {required this.radius, this.ring}) : super(borderSide: BorderSide.none);
  final GlassLook look;
  final double radius;
  final Color? ring;

  RRect _shape(Rect rect) => RRect.fromRectAndRadius(rect, Radius.circular(math.min(radius, rect.shortestSide / 2)));

  @override
  bool get isOutline => false;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(look.rim);

  @override
  InputBorder copyWith({BorderSide? borderSide}) => this;

  @override
  ShapeBorder scale(double t) => this;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path()..addRRect(_shape(rect).deflate(look.rim));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRRect(_shape(rect));

  @override
  void paint(Canvas canvas, Rect rect, {double? gapStart, double gapExtent = 0, double gapPercentage = 0, TextDirection? textDirection}) {
    if (rect.isEmpty) return;
    final shape = _shape(rect);
    final turn = (shape.tlRadiusY / rect.height).clamp(0.0, .5);
    final edge = ui.Gradient.linear(rect.topCenter, rect.bottomCenter, [look.rimTop, look.rimSide, look.rimSide, look.rimBottom], [0, turn, 1 - turn, 1]);
    canvas.drawDRRect(shape, shape.deflate(look.rim), Paint()..shader = edge);
    if (ring case final ring?) canvas.drawDRRect(shape.inflate(3), shape, Paint()..color = ring);
  }
}
