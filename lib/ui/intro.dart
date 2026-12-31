import 'package:material_ui/material_ui.dart';

import 'mark.dart';

/// Opening animation: the sign draws itself, a pulse runs through it, it lights up, the name appears,
/// and the whole picture dissolves into the app. It covers the second in which the codes are read,
/// waits if that takes longer, and a tap skips it.
class Intro extends StatefulWidget {
  const Intro({super.key, required this.ready, required this.onQuiet, required this.onDone});

  /// the app can be shown
  final bool ready;

  /// the drawing is finished: a good moment to build the app underneath
  final VoidCallback onQuiet;
  final VoidCallback onDone;

  static const length = Duration(milliseconds: 1200);
  static const leaving = Duration(milliseconds: 240);

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> with TickerProviderStateMixin {
  late final _draw = AnimationController(vsync: this, duration: Intro.length)..addListener(_quiet);
  late final _wait = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final _leave = AnimationController(vsync: this, duration: Intro.leaving)
    ..addStatusListener((s) {
      if (s.isCompleted) widget.onDone();
    });
  bool _still = false;
  bool _started = false;
  bool _told = false;
  bool _skip = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_still) {
      _draw.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _next());
    } else {
      _draw.forward().whenComplete(_next);
    }
  }

  @override
  void didUpdateWidget(Intro old) {
    super.didUpdateWidget(old);
    if (widget.ready && !old.ready) WidgetsBinding.instance.addPostFrameCallback((_) => _next());
  }

  @override
  void dispose() {
    _draw.dispose();
    _wait.dispose();
    _leave.dispose();
    super.dispose();
  }

  void _quiet() {
    if (_told || _draw.value < .83) return;
    _told = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onQuiet();
    });
  }

  /// Leaves when both the drawing and the app are finished, otherwise keeps the pulse alive.
  void _next() {
    if (!mounted || _leave.isAnimating || _leave.isCompleted) return;
    if (!_draw.isCompleted && !_skip) return;
    if (!widget.ready) {
      if (!_still && _draw.isCompleted) _wait.repeat();
      return;
    }
    _wait.stop();
    _still ? widget.onDone() : _leave.forward();
  }

  void _tap() {
    if (_leave.isAnimating || _leave.isCompleted) return;
    _skip = true;
    if (!_told) {
      _told = true;
      widget.onQuiet();
    }
    _next();
  }

  double _part(double from, double to, [Curve curve = Curves.easeOut]) => curve.transform(((_draw.value * Intro.length.inMilliseconds - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'كاشف الأعطال',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _tap,
          child: AnimatedBuilder(
            animation: Listenable.merge([_draw, _wait, _leave]),
            builder: (context, _) {
              final leave = Curves.easeIn.transform(_leave.value);
              final name = _part(640, 880, const Cubic(.2, .9, .3, 1));
              final line = _part(740, 980, const Cubic(.2, .9, .3, 1));
              return Opacity(
                opacity: 1 - leave,
                child: CustomPaint(
                  painter: _Ground(_part(0, 260)),
                  child: Center(
                    child: Transform.scale(
                      scale: 1 + .08 * leave,
                      child: LayoutBuilder(
                        builder: (context, size) {
                          final side = (size.maxWidth * .62).clamp(120.0, 280.0).clamp(0.0, size.maxHeight * .5);
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomPaint(
                                size: Size.square(side),
                                painter: _Sign(
                                  outline: _part(30, 440, const Cubic(.6, 0, .3, 1)),
                                  fill: _part(260, 520),
                                  parts: _part(340, 540),
                                  pulse: _part(460, 740, Curves.easeInOut),
                                  // flares up, then settles
                                  glow: _part(600, 780) * (1 - .25 * _part(780, 980, Curves.easeInOut)),
                                  spark: _wait.isAnimating ? _wait.value : null,
                                ),
                              ),
                              Opacity(
                                opacity: name,
                                child: Transform.scale(
                                  scale: .88 + .12 * name,
                                  child: const Text(
                                    'كاشف الأعطال',
                                    textScaler: TextScaler.noScaling,
                                    style: TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w700, fontSize: 32, height: 1.4, color: Color(0xFFF5F5F7), decoration: TextDecoration.none),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Opacity(
                                opacity: line,
                                child: const Text(
                                  'اعرف كود سيارتك وليش ظهر',
                                  textScaler: TextScaler.noScaling,
                                  style: TextStyle(fontFamily: 'PlexArabic', fontWeight: FontWeight.w400, fontSize: 15, height: 1.6, color: Color(0xFFB7B9CC), decoration: TextDecoration.none),
                                ),
                              ),
                              SizedBox(height: side * .16),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
}

class _Ground extends CustomPainter {
  const _Ground(this.light);
  final double light;

  @override
  void paint(Canvas canvas, Size size) => Mark.ground(canvas, Offset.zero & size, light);

  @override
  bool shouldRepaint(_Ground old) => old.light != light;
}

class _Sign extends CustomPainter {
  _Sign({required this.outline, required this.fill, required this.parts, required this.pulse, required this.glow, required this.spark}) : super(repaint: Mark.light);
  final double outline, fill, parts, pulse, glow;
  final double? spark;

  @override
  void paint(Canvas canvas, Size size) => Mark.paint(canvas, Offset.zero & size, outline: outline, fill: fill, parts: parts, pulse: pulse, glow: glow, spark: spark, light: Mark.light.value);

  @override
  bool shouldRepaint(_Sign old) => old.outline != outline || old.fill != fill || old.parts != parts || old.pulse != pulse || old.glow != glow || old.spark != spark;
}
