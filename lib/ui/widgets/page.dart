import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Graphite with a dot grid and coloured lights. It stays still while the page scrolls over it.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // the tabs share the one of the shell
    if (context.getElementForInheritedWidgetOfExactType<_OnBackdrop>() != null) return child;
    return _OnBackdrop(
      // without this a page that has no title bar gets a black strip behind the phone's own buttons
      child: AnnotatedRegion(
        value: context.palette.overlay,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: _BackdropPainter(context.palette, MediaQuery.devicePixelRatioOf(context)))),
            child,
          ],
        ),
      ),
    );
  }
}

class _OnBackdrop extends InheritedWidget {
  const _OnBackdrop({required super.child});

  @override
  bool updateShouldNotify(_OnBackdrop oldWidget) => false;
}

void _drawBackdrop(Canvas canvas, Size size, Palette palette) {
  canvas.drawRect(Offset.zero & size, Paint()..color = palette.page);
  // on a wide screen the lights keep the proportions of a phone, and stay at the edges
  final unit = size.width > size.height ? size.height * .75 : size.width;
  for (final g in palette.glows) {
    final centre = Offset(size.width * g.x, size.height * g.y);
    final w = unit * g.width, h = size.height * g.height;
    final ellipse = Matrix4.translationValues(centre.dx, centre.dy, 0)..multiply(Matrix4.diagonal3Values(w, h, 1));
    canvas.drawRect(
      Rect.fromCenter(center: centre, width: w * 1.4, height: h * 1.4),
      Paint()..shader = ui.Gradient.radial(Offset.zero, 1, [g.color, g.color.withValues(alpha: 0)], const [0, .7], TileMode.clamp, ellipse.storage),
    );
  }
  const step = 18.0;
  canvas.drawPoints(
    ui.PointMode.points,
    [
      for (var y = step / 2; y < size.height; y += step)
        for (var x = step / 2; x < size.width; x += step) Offset(x, y),
    ],
    Paint()
      ..color = palette.dots
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round,
  );
}

/// The backdrop, drawn once and kept as a picture for all pages and for the edges of the bars.
/// Drawing its lights and dots again for every frame took most of the time of a frame.
class _BackdropPicture extends ChangeNotifier {
  static final shared = _BackdropPicture();

  (Size, double, Palette)? _asked, _shown;
  ui.Image? _image;

  double get ratio => _shown!.$2;

  /// The last picture in these colours, if there is one.
  ui.Image? now(Palette palette) => _shown?.$3 == palette ? _image : null;

  /// The picture for this screen, or null while it is being made.
  ui.Image? of(Size size, double ratio, Palette palette) {
    final key = (size, ratio, palette);
    if (key == _shown) return _image;
    if (key != _asked && !size.isEmpty) unawaited(_make(key));
    return null;
  }

  Future<void> _make((Size, double, Palette) key) async {
    _asked = key;
    // the window of a browser is being resized: wait until it stays
    if (kIsWeb && _image != null) await Future<void>.delayed(const Duration(milliseconds: 120));
    if (key != _asked) return;
    final (size, ratio, palette) = key;
    final recorder = ui.PictureRecorder();
    _drawBackdrop(Canvas(recorder)..scale(ratio), size, palette);
    final drawing = recorder.endRecording();
    final image = await drawing.toImage((size.width * ratio).ceil(), (size.height * ratio).ceil());
    drawing.dispose();
    if (key != _asked) return image.dispose();
    _image?.dispose();
    _image = image;
    _shown = key;
    notifyListeners();
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.palette, this.ratio) : super(repaint: _BackdropPicture.shared);
  final Palette palette;

  /// pixels of the screen for each unit of length
  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    final image = _BackdropPicture.shared.of(size, ratio, palette);
    if (image == null) return _drawBackdrop(canvas, size, palette);
    canvas
      ..scale(1 / ratio) // the picture has one point for each pixel of the screen
      ..drawImage(image, Offset.zero, Paint());
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.palette != palette || old.ratio != ratio;
}

/// Draws the backdrop once more, over what scrolls there: the content melts away instead of being cut.
/// [rows] are heights with how solid it is there, from 0 to 1; [at] is where the canvas stands on the backdrop.
void _melt(Canvas canvas, Palette palette, double width, List<(double, double)> rows, Offset at) {
  final image = _BackdropPicture.shared.now(palette);
  final colour = image == null ? palette.page : const Color(0xFFFFFFFF);
  final corners = [
    for (final (y, _) in rows) ...[Offset(0, y), Offset(width, y)],
  ];
  final strip = ui.Vertices(
    ui.VertexMode.triangleStrip,
    corners,
    colors: [
      for (final (_, solid) in rows)
        for (var side = 0; side < 2; side++) colour.withValues(alpha: solid),
    ],
    textureCoordinates: image == null ? null : [for (final c in corners) (c + at) * _BackdropPicture.shared.ratio],
  );
  final paint = Paint()..color = const Color(0xFFFFFFFF);
  if (image != null) paint.shader = ui.ImageShader(image, TileMode.clamp, TileMode.clamp, Matrix4.identity().storage);
  canvas.drawVertices(strip, BlendMode.modulate, paint);
  strip.dispose();
}

/// What lies behind the title bar or behind the tabs.
class EdgePainter extends CustomPainter {
  EdgePainter.top(this.palette, ValueListenable<double> this.strength)
      : screen = null,
        super(repaint: Listenable.merge([strength, _BackdropPicture.shared]));
  EdgePainter.bottom(this.palette, Size this.screen)
      : strength = null,
        super(repaint: _BackdropPicture.shared);
  final Palette palette;

  /// size of the screen, for the bar at its lower end
  final Size? screen;

  /// 0 while nothing is behind the title bar
  final ValueListenable<double>? strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (screen case final screen?) {
      // the lower half of the tabs and what is under them
      _melt(canvas, palette, size.width, [(-14, 0), (size.height * .5, 1), (size.height, 1)], Offset(0, screen.height - size.height));
    } else if (strength!.value > 0) {
      // the bar and a strip below it
      _melt(canvas, palette, size.width, [(0, strength!.value), (size.height - 2, strength!.value), (size.height + 20, 0)], Offset.zero);
    }
  }

  @override
  bool shouldRepaint(EdgePainter old) => old.palette != palette || old.screen != screen || old.strength != strength;
}

/// A page on the backdrop, with the title bar all pages share.
class GlassPage extends StatefulWidget {
  const GlassPage({super.key, this.title, this.titleWidget, this.actions = const [], this.bar = true, required this.body});
  final String? title;
  final Widget? titleWidget;
  final List<Widget> actions;

  /// false for a page that draws its own top
  final bool bar;
  final Widget body;

  @override
  State<GlassPage> createState() => _GlassPageState();
}

class _GlassPageState extends State<GlassPage> {
  /// how far the content is behind the title bar, from 0 to 1
  final _behind = ValueNotifier<double>(0);

  @override
  void dispose() {
    _behind.dispose();
    super.dispose();
  }

  bool _scrolled(ScrollMetrics m, int depth) {
    if (depth == 0 && m.axis == Axis.vertical) _behind.value = (m.extentBefore / 24).clamp(0, 1);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.bar) return Backdrop(child: Scaffold(backgroundColor: Colors.transparent, body: widget.body));
    final back = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leadingWidth: 70,
          titleSpacing: back ? 0 : 16,
          title: widget.titleWidget ?? Text(widget.title!),
          actions: [
            for (final a in widget.actions) Padding(padding: const EdgeInsetsDirectional.only(start: 2), child: a),
            if (widget.actions.isNotEmpty) const SizedBox(width: 13),
          ],
          flexibleSpace: CustomPaint(size: Size.infinite, painter: EdgePainter.top(context.palette, _behind)),
        ),
        body: NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _scrolled(n.metrics, n.depth),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) => _scrolled(n.metrics, n.depth),
            child: RepaintBoundary(child: widget.body),
          ),
        ),
      ),
    );
  }
}

/// A list between fixed parts fades out at its ends, where there is more to see.
class SoftEnds extends StatefulWidget {
  const SoftEnds({super.key, required this.child});
  final Widget child;

  @override
  State<SoftEnds> createState() => _SoftEndsState();
}

class _SoftEndsState extends State<SoftEnds> {
  /// how much there is before and after what is seen, each from 0 to 1
  final _more = ValueNotifier((0.0, 0.0));

  @override
  void dispose() {
    _more.dispose();
    super.dispose();
  }

  bool _scrolled(ScrollMetrics m) {
    if (m.axis == Axis.vertical) _more.value = ((m.extentBefore / 20).clamp(0, 1), (m.extentAfter / 20).clamp(0, 1));
    return false;
  }

  Offset _at() => (context.findRenderObject()! as RenderBox).localToGlobal(
        Offset.zero,
        ancestor: context.getElementForInheritedWidgetOfExactType<_OnBackdrop>()?.findRenderObject(),
      );

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _scrolled(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => _scrolled(n.metrics),
          child: CustomPaint(foregroundPainter: _EndsPainter(context.palette, _more, _at), child: RepaintBoundary(child: widget.child)),
        ),
      );
}

class _EndsPainter extends CustomPainter {
  _EndsPainter(this.palette, this.more, this.at) : super(repaint: Listenable.merge([more, _BackdropPicture.shared]));
  final Palette palette;
  final ValueListenable<(double, double)> more;

  /// where the list stands on the backdrop
  final Offset Function() at;

  @override
  void paint(Canvas canvas, Size size) {
    final (before, after) = more.value;
    if (before > 0) _melt(canvas, palette, size.width, [(0, before), (20, 0)], at());
    if (after > 0) _melt(canvas, palette, size.width, [(size.height - 36, 0), (size.height, after)], at());
  }

  @override
  bool shouldRepaint(_EndsPainter old) => old.palette != palette || old.more != more;
}

/// The motion curve of the app: quick start, soft landing.
const soft = Cubic(.2, .8, .2, 1);

/// The next page fades in over the last one while rising. Both stand on the same backdrop, so only the content seems to move.
class RisePageTransitions extends PageTransitionsBuilder {
  const RisePageTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 200);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 140);

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final move = animation.drive(CurveTween(curve: soft));
    return FadeTransition(
      opacity: move,
      child: SlideTransition(position: move.drive(Tween(begin: const Offset(0, .02), end: Offset.zero)), child: child),
    );
  }
}
