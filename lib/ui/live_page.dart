import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../obd/live.dart';
import '../obd/platform.dart';
import '../obd/scan_controller.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

/// The running car: engine speed and road speed on two dials, everything else in small fields,
/// and a graph of the last half minute for the one that is picked.
class LivePage extends StatefulWidget {
  const LivePage({super.key, required this.scan});
  final ScanController scan;

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  LiveFeed? _feed;
  Live _picked = Live.rpm;

  /// place on the graph that is touched, from 0 (oldest) to 1
  double? _touched;

  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _open();
    // nobody looks while the app is in the background
    _life = AppLifecycleListener(onHide: _close, onShow: () => setState(_open));
  }

  @override
  void dispose() {
    _life.dispose();
    _close();
    super.dispose();
  }

  void _open() {
    _feed = widget.scan.openLive()
      ?..focus = _picked
      ..addListener(_changed);
    if (_feed != null) CarLink.keepAwake(true);
  }

  void _close() {
    _feed?.removeListener(_changed);
    widget.scan.closeLive();
    CarLink.keepAwake(false);
  }

  void _changed() => setState(() {});

  void _pick(Live item) {
    _feed?.focus = item;
    setState(() {
      _picked = item;
      _touched = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final feed = _feed;
    return GlassPage(
      title: 'العدادات المباشرة',
      body: PageWidth(
        child: ListView(
          padding: listEnd(context),
          children: switch (feed) {
            null => const [EmptyNote(icon: Icons.link_off, title: 'ماكو اتصال بالسيارة', text: 'ارجع واقرا السيارة أول، وبعدها افتح العدادات.')],
            LiveFeed(problem: _?) => [
              EmptyNote(
                icon: Icons.link_off,
                title: 'انقطع الاتصال',
                text: 'خلي الموبايل قريب من القطعة، وارجع اقرا السيارة مرة ثانية.',
                action: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('رجوع')),
              ),
            ],
            _ when feed.ready && feed.items.isEmpty => const [EmptyNote(icon: Icons.speed, title: 'السيارة ما تنطي قراءات مباشرة', text: 'بعض السيارات القديمة تنطي الكودات فقط.')],
            _ => _gauges(context, feed),
          },
        ),
      ),
    );
  }

  List<Widget> _gauges(BuildContext context, LiveFeed feed) {
    final p = context.palette;
    final rpm = feed.values[Live.rpm];
    final rest = [for (final i in feed.items) if (!i.quick) i];
    final wide = MediaQuery.textScalerOf(context).scale(1) > 1.45;
    final picked = feed.items.isEmpty || feed.items.contains(_picked) ? _picked : feed.items.first;
    return [
      if (widget.scan.demo)
        Padding(
          padding: const EdgeInsets.only(top: 2, bottom: 10),
          child: Block(
            tone: p.severity[1],
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            child: Text('سيارة وهمية: السواقة والأرقام محاكاة.', style: context.text.titleSmall!.copyWith(color: p.severity[1])),
          ),
        ),
      Rise(
        0,
        child: Block(
          look: p.hero,
          radius: 28,
          glow: p.glow(systemColors['P']!),
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
          child: Column(
            children: [
              // as in a car: engine speed on the left
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    for (final i in const [Live.rpm, Live.speed])
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: _Dial(item: i, value: feed.values[i], picked: i == picked, onTap: () => _pick(i)),
                        ),
                      ),
                  ],
                ),
              ),
              if (rpm != null && !feed.running)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text('المحرك مطفي. شغّله حتى تتحرك العدادات.', textAlign: TextAlign.center, style: context.text.bodySmall),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 11),
      Rise(1, child: _graph(context, feed, picked)),
      if (rest.isNotEmpty) ...[
        Rise(2, child: const BlockTitle('باقي القراءات', note: 'اضغط على أي قراءة حتى تشوف رسمها وشنو الطبيعي.')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < rest.length; i += wide ? 1 : 2)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : rowGap),
                  child: Rise(
                    3 + i ~/ 2,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var j = i; j < i + (wide ? 1 : 2); j++) ...[
                            if (j > i) const SizedBox(width: rowGap),
                            Expanded(
                              child: j < rest.length
                                  ? _Field(item: rest[j], value: feed.values[rest[j]], note: _note(feed, rest[j]), picked: rest[j] == picked, onTap: () => _pick(rest[j]))
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Text('لا تباوع على الموبايل وأنت تسوق. خلي اللي يمّك يقرا الأرقام.', style: context.text.bodySmall),
        ),
      ],
    ];
  }

  (Severity, String)? _note(LiveFeed feed, Live item) => switch (feed.values[item]) {
    final value? => item.judge(value, running: feed.running),
    null => null,
  };

  Widget _graph(BuildContext context, LiveFeed feed, Live item) {
    final p = context.palette;
    final now = feed.now;
    final points = [for (final (at, value) in feed.past(item)) (1 - (now - at).inMilliseconds / LiveFeed.span.inMilliseconds, value)];
    final note = _note(feed, item);
    // the point nearest to the finger
    final touched = _touched == null || points.isEmpty ? null : points.reduce((a, b) => (a.$1 - _touched!).abs() <= (b.$1 - _touched!).abs() ? a : b);
    final shown = touched?.$2 ?? feed.values[item];
    final ago = touched == null ? 0 : ((1 - touched.$1) * LiveFeed.span.inSeconds).round();
    void touch(Offset at, double width) => setState(() => _touched = ((at.dx - _GraphPainter.left) / (width - _GraphPainter.left - _GraphPainter.right)).clamp(0, 1));
    return Block(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(item.label, style: context.text.titleMedium)),
              const SizedBox(width: 10),
              _Reading(item: item, value: shown, size: 20),
            ],
          ),
          Text(touched == null || ago == 0 ? 'آخر 30 ثانية' : 'قبل ${plural(ago, 'ثانية', 'ثانيتين', 'ثواني', 'ثانية')}', style: context.text.labelSmall),
          const SizedBox(height: 8),
          Semantics(
            label: 'رسم ${item.label} بآخر 30 ثانية',
            child: LayoutBuilder(
              builder: (context, size) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => touch(d.localPosition, size.maxWidth),
                onHorizontalDragUpdate: (d) => touch(d.localPosition, size.maxWidth),
                onHorizontalDragEnd: (_) => setState(() => _touched = null),
                onTapUp: (_) => setState(() => _touched = null),
                child: CustomPaint(
                  size: Size(size.maxWidth, 128),
                  painter: _GraphPainter(points: points, scale: graphScale(item, points.map((e) => e.$2)), palette: p, touched: touched, digits: item.digits, label: context.text.labelSmall!.copyWith(fontFamily: mono, fontSize: 10.5)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (note != null) Padding(padding: const EdgeInsets.only(bottom: 6), child: Tag(note.$2, color: p.of(note.$1), icon: Icons.warning_amber_rounded)),
          Text(item.about, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

String _number(Live item, double value) {
  final text = value.toStringAsFixed(item.digits);
  if (item == Live.rpm) return thousands((value / 10).round() * 10);
  final signed = item == Live.shortTrim || item == Live.longTrim;
  return signed && value >= .5 ? '+$text' : (text == '-0' ? '0' : text);
}

/// The number with its unit, always left to right.
class _Reading extends StatelessWidget {
  const _Reading({required this.item, required this.value, required this.size});
  final Live item;
  final double? value;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final latin = RegExp('[A-Za-z%°]').hasMatch(item.unit);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      textDirection: latin ? TextDirection.ltr : TextDirection.rtl,
      children: [
        CodeText(value == null ? '…' : _number(item, value!), size: size),
        const SizedBox(width: 4),
        Text(item.unit, textDirection: latin ? TextDirection.ltr : TextDirection.rtl, style: context.text.labelSmall!.copyWith(color: p.dim)),
      ],
    );
  }
}

class _Dial extends StatelessWidget {
  const _Dial({required this.item, required this.value, required this.picked, required this.onTap});
  final Live item;
  final double? value;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: true,
      selected: picked,
      label: '${item.label} ${value == null ? '' : '${_number(item, value!)} ${item.unit}'}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 1.25,
          // the car answers a few times a second; in between the hand goes on moving
          child: LayoutBuilder(
            builder: (context, size) {
              final unit = (size.maxWidth / 150).clamp(.8, 1.8);
              return TweenAnimationBuilder<double>(
                tween: Tween(end: value ?? 0),
                duration: still ? Duration.zero : const Duration(milliseconds: 320),
                curve: Curves.easeOut,
                builder: (context, shown, _) => CustomPaint(
                  painter: _DialPainter(part: ((shown - item.min) / (item.max - item.min)).clamp(0, 1), red: item == Live.rpm ? 6500 / 8000 : null, steps: item == Live.rpm ? 8 : 11, unit: unit, palette: p),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20 * unit, 32 * unit, 20 * unit, 0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              value == null ? '…' : _number(item, shown),
                              textDirection: TextDirection.ltr,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(fontFamily: mono, fontWeight: FontWeight.w600, fontSize: 30 * unit, height: 1.15, color: p.ink),
                            ),
                          ),
                        ),
                        Text(item.unit, textDirection: TextDirection.rtl, textScaler: TextScaler.noScaling, style: context.text.labelSmall!.copyWith(fontSize: 11.5 * unit, color: p.dim)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A dial of 240 degrees, open at the bottom.
class _DialPainter extends CustomPainter {
  const _DialPainter({required this.part, required this.red, required this.steps, required this.unit, required this.palette});
  final double part;

  /// where the red zone begins, as a share of the scale
  final double? red;
  final int steps;

  /// 1 on a phone, more on a larger screen
  final double unit;
  final Palette palette;

  static const _from = 150 * math.pi / 180, _sweep = 240 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final width = 9 * unit;
    final radius = math.min(size.width, size.height * 1.25) / 2 - width / 2;
    final centre = Offset(size.width / 2, radius + width / 2);
    final rect = Rect.fromCircle(center: centre, radius: radius);
    Paint stroke(Color color, double w) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w;
    canvas.drawArc(rect, _from, _sweep, false, stroke(palette.accent.withValues(alpha: palette.dark ? .16 : .15), width));
    if (red case final red?) canvas.drawArc(rect.deflate(width / 2 + 4 * unit), _from + _sweep * red, _sweep * (1 - red), false, stroke(palette.severity[3], 2.5 * unit));
    for (var i = 0; i <= steps; i++) {
      final way = Offset.fromDirection(_from + _sweep * i / steps);
      final hot = red != null && i / steps >= red!;
      canvas.drawLine(centre + way * (radius - width / 2 - 8 * unit), centre + way * (radius - width / 2 - 13 * unit), stroke(hot ? palette.severity[3] : palette.ink.withValues(alpha: .34), 1.8 * unit));
    }
    if (part > .002) {
      canvas.drawArc(rect, _from, _sweep * part, false, stroke(palette.accent, width));
      final tip = centre + Offset.fromDirection(_from + _sweep * part) * radius;
      canvas
        ..drawCircle(tip, 7.5 * unit, Paint()..color = palette.accent.withValues(alpha: .28))
        ..drawCircle(tip, 3 * unit, Paint()..color = palette.dark ? Colors.white : palette.page);
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) => old.part != part || old.unit != unit || old.palette != palette;
}

/// One reading: name, number, and where it stands on its scale.
class _Field extends StatelessWidget {
  const _Field({required this.item, required this.value, required this.note, required this.picked, required this.onTap});
  final Live item;
  final double? value;
  final (Severity, String)? note;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = note == null ? p.accent : p.of(note!.$1);
    return Semantics(
      button: true,
      selected: picked,
      child: Glass(
        radius: 18,
        look: picked ? p.picked : null,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(13, 10, 13, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(item.label, style: context.text.labelMedium!.copyWith(color: p.ink2)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _Reading(item: item, value: value, size: 20),
                if (note != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Icon(Icons.warning_amber_rounded, size: 14, color: color), const SizedBox(width: 3), Text(note!.$2, style: context.text.labelSmall!.copyWith(color: color, fontWeight: FontWeight.w600))],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 4,
              width: double.infinity,
              child: CustomPaint(painter: _ScalePainter(value == null ? null : ((value! - item.min) / (item.max - item.min)).clamp(0, 1), item.min < 0 ? -item.min / (item.max - item.min) : 0, color)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A thin bar from the zero of the scale to the value.
class _ScalePainter extends CustomPainter {
  const _ScalePainter(this.part, this.zero, this.color);
  final double? part;
  final double zero;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const round = Radius.circular(2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, round), Paint()..color = color.withValues(alpha: .18));
    if (part case final part?) {
      final a = math.min(part, zero) * size.width, b = math.max(part, zero) * size.width;
      canvas.drawRRect(RRect.fromLTRBR(a, 0, math.max(b, a + 4), size.height, round), Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_ScalePainter old) => old.part != part || old.color != color;
}

/// The last half minute as one line. Time runs from left to right, now is at the right edge.
class _GraphPainter extends CustomPainter {
  const _GraphPainter({required this.points, required this.scale, required this.palette, required this.touched, required this.digits, required this.label});

  /// time from 0 to 1, and value
  final List<(double, double)> points;
  final (double, double) scale;
  final Palette palette;
  final (double, double)? touched;
  final int digits;
  final TextStyle label;

  static const left = 40.0, right = 7.0, _top = 7.0, _bottom = 7.0;

  @override
  void paint(Canvas canvas, Size size) {
    final (low, high) = scale;
    final area = Rect.fromLTRB(left, _top, size.width - right, size.height - _bottom);
    double y(double value) => area.bottom - (value - low) / (high - low) * area.height;
    Offset at((double, double) e) => Offset(area.left + e.$1 * area.width, y(e.$2));
    final grid = Paint()
      ..color = palette.line
      ..strokeWidth = 1;
    for (final value in [low, (low + high) / 2, high]) {
      canvas.drawLine(Offset(area.left, y(value)), Offset(area.right, y(value)), grid);
      final text = TextPainter(
        text: TextSpan(text: value.abs() >= 1000 ? thousands(value.round()) : value.toStringAsFixed((high - low) < 4 || value != value.roundToDouble() ? 1 : 0), style: label),
        textDirection: TextDirection.ltr,
      )..layout();
      text
        ..paint(canvas, Offset(area.left - 8 - text.width, y(value) - text.height / 2))
        ..dispose();
    }
    if (points.length < 2) return;
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(area.left, 0, size.width, size.height));
    final line = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (final e in points.skip(1)) {
      line.lineTo(at(e).dx, at(e).dy);
    }
    // filled only down to a real zero
    if (low == 0) {
      final under = Path.from(line)
        ..lineTo(at(points.last).dx, area.bottom)
        ..lineTo(at(points.first).dx, area.bottom)
        ..close();
      canvas.drawPath(under, Paint()..shader = ui.Gradient.linear(area.topCenter, area.bottomCenter, [palette.accent.withValues(alpha: .16), palette.accent.withValues(alpha: .03)]));
    }
    canvas
      ..drawPath(
        line,
        Paint()
          ..color = palette.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      )
      ..restore();
    final mark = at(touched ?? points.last);
    if (touched != null) canvas.drawLine(Offset(mark.dx, area.top), Offset(mark.dx, area.bottom), Paint()..color = palette.ink.withValues(alpha: .4));
    canvas
      ..drawCircle(mark, 6, Paint()..color = palette.page)
      ..drawCircle(mark, 4, Paint()..color = palette.accent);
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}
