import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../car/build.dart';
import '../../car/fails.dart';
import '../../car/names.dart';
import '../../car/places.dart';
import '../../car/shape.dart';
import '../../car/systems.dart';
import '../../data/models.dart';
import '../code_page.dart';
import '../lists_page.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';
import 'garage.dart';
import 'place_card.dart';
import 'signs.dart';
import 'view.dart';

/// Opens the car on the whole screen, with the places of [entries] in it.
void openCar(BuildContext context, {List<CodeEntry> entries = const [], int? first, int? part, bool explain = true}) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CarPage(entries: entries, first: first, part: part, explain: explain), settings: const RouteSettings(name: '/car')));

/// The car to look around in: turned, enlarged, taken apart, with the engine running. A touch on a piece says what it is.
class CarPage extends StatefulWidget {
  const CarPage({super.key, this.entries = const [], this.first, this.part, this.explain = true});
  final List<CodeEntry> entries;

  /// which of them is shown first; without it all of them together
  final int? first;

  /// number of a part in the database, to begin with its piece
  final int? part;

  /// Offers the explanation of a code. Not needed when that is where the user came from.
  final bool explain;

  @override
  State<CarPage> createState() => _CarPageState();
}

class _CarPageState extends State<CarPage> {
  final _view = GlobalKey<CarViewState>();
  List<Fault>? _faults;
  Layout _layout = Layout.inline;
  Car? _car;

  /// the code that is shown, the piece that was touched, the system that was picked
  int? _fault, _piece;
  CarSystem _system = CarSystem.all;
  double _apart = 0;
  bool _running = false;
  double _low = 200;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_faults != null) return;
    final db = AppScope.of(context).db;
    final faults = _faults = [for (final e in widget.entries) Fault(db, e)];
    _fault = faults.length == 1 ? 0 : widget.first;
    if (widget.part case final part?) {
      final place = _start = placeIn(db.parts[part].id, '', '');
      _bring(place.layout);
    } else {
      _bring(Fault.layoutOf(faults));
    }
  }

  /// where the page begins, until the car is there
  Place? _start;

  void _come(Car car) {
    _car = car;
    if (_start case final place?) _piece = car.focus.find(place.pieces).firstOrNull;
    _start = null;
  }

  void _bring(Layout layout) {
    _layout = layout;
    final ready = Garage.ready(layout);
    if (ready != null) return _come(ready);
    Garage.get(layout).then((car) {
      if (mounted && _layout == layout) setState(() => _come(car));
    });
  }

  void _pick(CarSystem system) {
    HapticFeedback.selectionClick();
    setState(() {
      _system = system;
      _fault = _piece = null;
      _running = system == CarSystem.engine;
      if (system.layout case final only? when only != _layout) _bring(only);
    });
  }

  void _touch(int? piece) => setState(() => _piece = piece == _piece ? null : piece);

  void _show(int? fault) => setState(() {
        _fault = fault;
        _piece = null;
        _system = CarSystem.all;
      });

  Spot? _spot(Car car) {
    if (_piece case final piece? when piece < car.model.pieces.length) return Spot([piece], label: car.name(piece));
    return _fault == null ? null : _faults![_fault!].spot(car);
  }

  List<Pin> _pins(Car car) => _faults!.length < 2 || _piece != null || _system != CarSystem.all ? const [] : Fault.pins(_faults!, car, context.palette, but: _fault);

  /// What runs through the system in view.
  List<Flowing> _flows(Car car) {
    if (_fault != null || _piece != null) return const [];
    final dark = context.palette.dark, model = car.model, bolt = dark ? const Color(0xFFFFD166) : const Color(0xFFD98A00);
    List<V> soft(List<V> way) => smoothLine(way, way.length * 5);
    final ways = _system == CarSystem.all && _running ? const {'air': Medium.air, 'fuel': Medium.fuel, 'exhaust': Medium.exhaust, 'water': Medium.water} : _system.ways;
    return [
      for (final MapEntry(key: name, value: medium) in ways.entries)
        for (final way in model.ways[name] ?? const <List<V>>[])
          Flowing(soft(way), medium == null ? (name == 'bus' ? (dark ? const Color(0xFF4ADE9C) : const Color(0xFF0B9B66)) : bolt) : Signs.colourOf(medium, dark), speed: medium == null ? 90 : 46),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final car = _car, faults = _faults!;
    return GlassPage(
      title: faults.isEmpty ? 'مجسم السيارة' : (faults.length == 1 ? 'مكان العطل' : 'أعطال سيارتك'),
      under: PreferredSize(
        preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(18) + 36),
        child: _Systems(picked: _system, onPick: _pick),
      ),
      actions: [IconButton(tooltip: 'رجّع المشهد', onPressed: () => _view.currentState?.again(), icon: const Icon(Icons.center_focus_strong_rounded, size: 21))],
      body: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth > 760, end = MediaQuery.paddingOf(context).bottom + 10, most = wide ? box.maxHeight - 20 - end : box.maxHeight * .56;
          final kinds = _system == CarSystem.all || car == null ? null : {for (final (i, k) in car.focus.kinds.indexed) if (_system.kinds.contains(k)) i};
          return Stack(
            fit: StackFit.expand,
            children: [
              if (car == null)
                Padding(padding: EdgeInsets.only(bottom: wide ? 0 : _low), child: const Center(child: SizedBox.square(dimension: 30, child: CircularProgressIndicator(strokeWidth: 2.6))))
              else
                CarView(
                  key: _view,
                  car: car,
                  free: true,
                  spot: _spot(car),
                  system: kinds,
                  apart: _apart,
                  running: _running,
                  flows: _flows(car),
                  pins: _pins(car),
                  onTap: _touch,
                  onPin: (n) => _show(n - 1),
                  cover: wide ? const EdgeInsets.only(right: 408) : EdgeInsets.only(bottom: _low + end),
                  label: 'سيارة ثلاثية الأبعاد. حرّكها بإصبعك وكبّرها بإصبعين.',
                ),
              Positioned(
                left: wide ? null : 10,
                right: wide ? 16 : 10,
                width: wide ? 380 : null,
                top: wide ? 10 : null,
                bottom: wide ? null : end,
                child: _Measured(
                  onHeight: (h) => h == _low || wide ? null : setState(() => _low = h),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: math.max(150, most)),
                    child: Glass(
                      look: context.palette.bar,
                      radius: 26,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(0, 14, 0, 8), child: _panel(context, car)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _panel(BuildContext context, Car? car) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_faults!.length > 1 && _piece == null && _system == CarSystem.all) _Codes(faults: _faults!, picked: _fault, onPick: _show),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 17), child: _words(context, car)),
        ],
      );

  Widget _words(BuildContext context, Car? car) {
    final faults = _faults!, fault = _fault == null ? null : faults[_fault!];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_piece != null && car != null && _piece! < car.model.pieces.length)
          _PieceText(car: car, piece: _piece!, from: widget.part, onClose: () => _touch(null))
        else if (fault != null) ...[
          if (faults.length > 1) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(fault.entry.title, style: context.text.bodyMedium!.copyWith(color: context.palette.dim))),
          FaultText(fault, brief: true),
          if (widget.explain)
            Padding(
              padding: const EdgeInsets.only(top: 9),
              child: OutlinedButton.icon(onPressed: () => openEntry(context, fault.entry), icon: const Icon(Icons.menu_book_rounded, size: 18), label: Text('شرح ${ltr(fault.entry.code)} كامل')),
            ),
        ] else ...[
          Text(faults.length > 1 && _system == CarSystem.all ? 'كل رقم هو كود من سيارتك' : (_system == CarSystem.all ? 'السيارة من داخل' : _system.label), style: context.text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(faults.length > 1 && _system == CarSystem.all ? 'اضغط على الرقم حتى تقرّب الكاميرا على مكانه.' : _system.works, style: context.text.bodyMedium),
          if (_system.layout == null) ...[
            const SizedBox(height: 11),
            Seg(
              options: const [(Layout.inline, '4 سلندر'), (Layout.v6, 'V6'), (Layout.v8, 'V8'), (Layout.hybrid, 'هايبرد')],
              value: _layout == Layout.v12 ? Layout.v8 : _layout,
              onChanged: (l) => setState(() => _bring(l)),
            ),
          ],
        ],
        const SizedBox(height: 5),
        _Controls(apart: _apart, running: _running, onApart: (v) => setState(() => _apart = v), onRun: () => setState(() => _running = !_running)),
      ],
    );
  }
}

/// The systems of the car in one row.
class _Systems extends StatelessWidget {
  const _Systems({required this.picked, required this.onPick});
  final CarSystem picked;
  final ValueChanged<CarSystem> onPick;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
        child: Row(
          children: [
            for (final s in CarSystem.values) Padding(padding: const EdgeInsetsDirectional.only(end: 8), child: Pill.text(s.label, selected: s == picked, onTap: () => onPick(s))),
          ],
        ),
      );
}

/// The codes of the car, with the number they have on it.
class _Codes extends StatelessWidget {
  const _Codes({required this.faults, required this.picked, required this.onPick});
  final List<Fault> faults;
  final int? picked;
  final ValueChanged<int?> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 17),
        child: Row(
          children: [
            Padding(padding: const EdgeInsetsDirectional.only(end: 7), child: Pill.text('الكل', selected: picked == null, onTap: () => onPick(null))),
            for (final (i, f) in faults.indexed)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 7),
                child: Pill(
                  selected: picked == i,
                  onTap: () => onPick(i),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: p.of(f.entry.severity), shape: BoxShape.circle),
                        child: Text('${i + 1}', textScaler: TextScaler.noScaling, style: TextStyle(fontFamily: mono, fontSize: 12, height: 1.1, fontWeight: FontWeight.w600, color: p.dark ? const Color(0xFF0B0D12) : Colors.white)),
                      ),
                      const SizedBox(width: 8),
                      CodeText(f.entry.code, size: 14.5),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What the touched piece is, where it is and what it does.
class _PieceText extends StatelessWidget {
  const _PieceText({required this.car, required this.piece, required this.from, required this.onClose});
  final Car car;
  final int piece;

  /// the part whose page the user comes from
  final int? from;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final db = AppScope.of(context).db, id = car.model.pieces[piece].id, where = whereOf(id), part = partOfKind[kindOf(id)];
    final at = part == null ? -1 : db.parts.indexWhere((p) => p.id == part);
    final count = at < 0 || part == 'network' ? 0 : db.tables['generic']!.where((e) => e.comp == at).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(car.name(piece), style: context.text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700))),
            IconButton(tooltip: 'سد', visualDensity: VisualDensity.compact, onPressed: onClose, icon: const Icon(Icons.close_rounded, size: 20)),
          ],
        ),
        if (where.isNotEmpty) Text(where, style: context.text.bodyMedium),
        if (at >= 0 && db.parts[at].what.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(db.parts[at].what, style: context.text.bodySmall!.copyWith(height: 1.6))),
        if (count > 0 && at != from)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: OutlinedButton.icon(onPressed: () => openPart(context, at), icon: const Icon(Icons.format_list_bulleted_rounded, size: 18), label: Text('كوداتها (${thousands(count)})')),
          ),
      ],
    );
  }
}

/// Runs the engine and takes the car apart.
class _Controls extends StatelessWidget {
  const _Controls({required this.apart, required this.running, required this.onApart, required this.onRun});
  final double apart;
  final bool running;
  final ValueChanged<double> onApart;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        TextButton.icon(
          onPressed: onRun,
          icon: Icon(running ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 21),
          label: Text(running ? 'طفّي المحرك' : 'شغّل المحرك'),
        ),
        const SizedBox(width: 10),
        Text('تفكيك', style: context.text.labelMedium!.copyWith(color: p.dim)),
        Expanded(
          child: SliderTheme(
            data: SliderThemeData(trackHeight: 3, activeTrackColor: p.accent, inactiveTrackColor: p.line, thumbColor: p.ink, overlayColor: p.accent.withValues(alpha: .16), thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, elevation: 0, pressedElevation: 0)),
            child: Slider(value: apart, onChanged: onApart, semanticFormatterCallback: (v) => 'تفكيك ${(v * 100).round()} بالمية'),
          ),
        ),
      ],
    );
  }
}

/// Reports the height of its child.
class _Measured extends SingleChildRenderObjectWidget {
  const _Measured({required this.onHeight, required super.child});
  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMeasured(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderMeasured renderObject) => renderObject.onHeight = onHeight;
}

class _RenderMeasured extends RenderProxyBox {
  _RenderMeasured(this.onHeight);
  ValueChanged<double> onHeight;
  double? _told;

  @override
  void performLayout() {
    super.performLayout();
    if (size.height == _told) return;
    final height = _told = size.height;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
  }
}
