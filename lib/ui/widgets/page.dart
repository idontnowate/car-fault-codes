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
    if (context.getElementForInheritedWidgetOfExactType<_OnBackdrop>() != null) return RiseScope(child: child);
    return _OnBackdrop(
      // without this a page that has no title bar gets a black strip behind the phone's own buttons
      child: AnnotatedRegion(
        value: context.palette.overlay,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: _BackdropPainter(context.palette), isComplex: true)),
            RiseScope(child: child),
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

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter(this.palette);
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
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

  @override
  bool shouldRepaint(_BackdropPainter old) => old.palette != palette;
}

/// The backdrop once more, over what scrolls behind a bar: the content melts away instead of being cut.
class EdgePainter extends CustomPainter {
  EdgePainter.top(this.palette, this.screen, this.strength)
      : top = true,
        super(repaint: strength);
  const EdgePainter.bottom(this.palette, this.screen)
      : top = false,
        strength = null;
  final Palette palette;
  final Size screen;
  final bool top;

  /// 0 while nothing is behind the bar
  final ValueListenable<double>? strength;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = strength?.value ?? 1;
    if (alpha == 0) return;
    // the bar and a strip below it, or the lower half of the tabs and what is under them
    final (all, from, to) = top
        ? (Rect.fromLTRB(0, 0, size.width, size.height + 20), size.height - 2, size.height + 20)
        : (Rect.fromLTRB(0, -14, size.width, size.height), size.height * .5, -14.0);
    canvas
      ..save()
      ..clipRect(all)
      ..saveLayer(all, Paint()..color = Color.fromRGBO(0, 0, 0, alpha))
      ..save()
      ..translate(0, top ? 0 : size.height - screen.height);
    _BackdropPainter(palette).paint(canvas, screen);
    canvas
      ..restore()
      ..drawRect(
        all,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = ui.Gradient.linear(Offset(0, from), Offset(0, to), const [Color(0xFF000000), Color(0x00000000)]),
      )
      ..restore()
      ..restore();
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
          flexibleSpace: CustomPaint(size: Size.infinite, painter: EdgePainter.top(context.palette, MediaQuery.sizeOf(context), _behind)),
        ),
        body: NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _scrolled(n.metrics, n.depth),
          child: NotificationListener<ScrollNotification>(onNotification: (n) => _scrolled(n.metrics, n.depth), child: widget.body),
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

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _scrolled(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => _scrolled(n.metrics),
          child: ValueListenableBuilder(
            valueListenable: _more,
            builder: (context, more, child) => ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => ui.Gradient.linear(
                r.topCenter,
                r.bottomCenter,
                [Color.fromRGBO(0, 0, 0, 1 - more.$1), const Color(0xFF000000), const Color(0xFF000000), Color.fromRGBO(0, 0, 0, 1 - more.$2)],
                [0, 20 / r.height.clamp(60, double.infinity), 1 - 36 / r.height.clamp(60, double.infinity), 1],
              ),
              child: child,
            ),
            child: widget.child,
          ),
        ),
      );
}

/// Runs once when a page opens; the [Rise] widgets inside follow it one after the other.
class RiseScope extends StatefulWidget {
  const RiseScope({super.key, required this.child});
  final Widget child;

  @override
  State<RiseScope> createState() => _RiseScopeState();
}

class _RiseScopeState extends State<RiseScope> with SingleTickerProviderStateMixin {
  late final _run = AnimationController(vsync: this, duration: const Duration(milliseconds: 820));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    MediaQuery.disableAnimationsOf(context) ? _run.value = 1 : _run.forward();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Run(_run, child: widget.child);
}

class _Run extends InheritedWidget {
  const _Run(this.run, {required super.child});
  final Animation<double> run;

  @override
  bool updateShouldNotify(_Run old) => old.run != run;
}

/// The motion curve of the app: quick start, soft landing.
const soft = Cubic(.2, .8, .2, 1);

/// Fades in while moving up a little. What comes into view later, by scrolling, is simply there.
class Rise extends StatelessWidget {
  const Rise(this.order, {super.key, required this.child});

  /// place in the line: each one starts 40 ms after the one before
  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final run = context.dependOnInheritedWidgetOfExactType<_Run>()?.run;
    if (run == null) return child;
    final from = .049 * order.clamp(0, 10);
    final move = run.drive(CurveTween(curve: Interval(from, from + .51, curve: soft)));
    return FadeTransition(
      opacity: move,
      child: AnimatedBuilder(animation: move, builder: (_, child) => Transform.translate(offset: Offset(0, 12 * (1 - move.value)), child: child), child: child),
    );
  }
}

/// The next page fades in over the last one while rising. Both stand on the same backdrop, so only the content seems to move.
class RisePageTransitions extends PageTransitionsBuilder {
  const RisePageTransitions();

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 220);

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    final move = animation.drive(CurveTween(curve: soft));
    return FadeTransition(
      opacity: move,
      child: SlideTransition(position: move.drive(Tween(begin: const Offset(0, .02), end: Offset.zero)), child: child),
    );
  }
}
