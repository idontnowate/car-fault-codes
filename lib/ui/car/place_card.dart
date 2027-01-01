import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../car/build.dart';
import '../../car/fails.dart';
import '../../car/inside/suspects.dart';
import '../../car/places.dart';
import '../../data/database.dart';
import '../../data/models.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'car_page.dart';
import 'garage.dart';
import 'in_view.dart';
import 'signs.dart';
import 'view.dart';

/// Everything the 3D car needs to know about one code.
class Fault {
  Fault._(this.entry, this.place, this.fail, this.medium, this.unit);

  factory Fault(CodeDatabase db, CodeEntry entry) {
    final part = db.part(entry).id;
    return Fault._(entry, placeOf(db, entry), failOf(part, db.faults[entry.fault], entry.ar), mediumOf(part), unitOf(part, entry.code));
  }

  final CodeEntry entry;
  final Place place;
  final Fail fail;
  final Medium medium;
  final String unit;

  /// what glows in [car]
  Spot spot(Car car) {
    final pieces = car.focus.find(place.pieces);
    return Spot(pieces, label: place.name, fail: fail, medium: medium, unit: unit);
  }

  /// A pin for each code of [faults], but for the one at [but].
  static List<Pin> pins(List<Fault> faults, Car car, Palette p, {int? but}) => [
        for (final (i, f) in faults.indexed)
          if (i != but)
            if (car.focus.find(f.place.pieces).firstOrNull case final piece?) Pin(piece, i + 1, p.of(f.entry.severity)),
      ];

  /// The car that has the places of all [faults]: the one with the most cylinders.
  static Layout layoutOf(List<Fault> faults) => faults.fold(Layout.inline, (most, f) => f.place.layout.index > most.index ? f.place.layout : most);
}

/// The inner pieces of [part] that a code points to, the most likely one first.
List<int> suspectsOf(CodeDatabase db, Opened part, Fault fault) => suspects(part.part.id, part.bits, fault.fail, comp: db.part(fault.entry).id, title: fault.entry.ar, causes: [for (final c in fault.entry.causes) db.causes[c ~/ 3].text]);

/// Shows something with a car as soon as the car is ready.
class CarBox extends StatefulWidget {
  const CarBox({super.key, required this.layout, required this.builder});
  final Layout layout;
  final Widget Function(BuildContext context, Car car) builder;

  @override
  State<CarBox> createState() => _CarBoxState();
}

class _CarBoxState extends State<CarBox> {
  late Car? _car = Garage.ready(widget.layout);

  @override
  void initState() {
    super.initState();
    if (_car != null) return;
    Garage.get(widget.layout).then((car) {
      if (mounted) setState(() => _car = car);
    });
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        child: _car == null ? const Center(child: SizedBox.square(dimension: 26, child: CircularProgressIndicator(strokeWidth: 2.4))) : widget.builder(context, _car!),
      );
}

/// "Larger", over a corner of a model.
class LargerButton extends StatelessWidget {
  const LargerButton(this.onTap, {super.key});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Glass(
        look: context.palette.bar,
        radius: 99,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.open_in_full_rounded, size: 15, color: context.palette.ink),
            const SizedBox(width: 7),
            Text('كبّر', style: context.text.labelMedium!.copyWith(color: context.palette.ink, fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

/// "Where is the fault?": the car in 3D, with the piece of the code glowing in it.
class PlaceCard extends StatefulWidget {
  const PlaceCard({super.key, required this.entry});
  final CodeEntry entry;

  @override
  State<PlaceCard> createState() => _PlaceCardState();
}

class _PlaceCardState extends State<PlaceCard> {
  Fault? _fault;

  /// codes whose flight was seen already: when the card comes back into view it stands still
  static final _seen = <String>{};
  late final bool _fly = _seen.add(widget.entry.id);

  void _open() => openCar(context, entries: [widget.entry], explain: false);

  @override
  Widget build(BuildContext context) {
    final fault = _fault ??= Fault(AppScope.of(context).db, widget.entry), p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BlockTitle('وين العطل؟', note: 'اسحب يمين ويسار حتى تدوّر السيارة.'),
        _Stage(
          height: 286,
          layout: fault.place.layout,
          builder: (car) {
            final spot = fault.spot(car);
            return [
              CarView(car: car, spot: spot, fly: _fly, onTap: (_) => _open(), label: 'سيارة ثلاثية الأبعاد، والقطعة المضوية بيها هي ${fault.place.name}'),
              PositionedDirectional(bottom: 12, start: 12, child: IgnorePointer(child: CustomPaint(size: const Size(84, 38), painter: PlaceMap(car.model.pieces[spot.pieces.first].spot, p)))),
            ];
          },
          onOpen: _open,
          child: Padding(padding: const EdgeInsets.fromLTRB(17, 14, 17, 15), child: FaultText(fault)),
        ),
      ],
    );
  }
}

/// The car with a number at every place that a code of it points to.
class FaultMap extends StatefulWidget {
  const FaultMap({super.key, required this.entries});
  final List<CodeEntry> entries;

  @override
  State<FaultMap> createState() => _FaultMapState();
}

class _FaultMapState extends State<FaultMap> {
  List<Fault>? _faults;

  @override
  Widget build(BuildContext context) {
    final db = AppScope.of(context).db, faults = _faults ??= [for (final e in widget.entries) Fault(db, e)];
    void open([int? first]) => openCar(context, entries: widget.entries, first: first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const BlockTitle('وين أعطال سيارتك؟', note: 'كل رقم مكان عطل. اضغط عليه حتى تشوفه من قريب.'),
        _Stage(
          height: 236,
          layout: Fault.layoutOf(faults),
          builder: (car) => [
            CarView(car: car, pins: Fault.pins(faults, car, context.palette), onPin: (n) => open(n - 1), onTap: (_) => open(), label: 'سيارة ثلاثية الأبعاد، وعليها أماكن ${codesCount(faults.length)}'),
          ],
          onOpen: open,
        ),
      ],
    );
  }
}

/// A pane of glass with the car in it, and more below.
class _Stage extends StatelessWidget {
  const _Stage({required this.height, required this.layout, required this.builder, required this.onOpen, this.child});
  final double height;
  final Layout layout;
  final List<Widget> Function(Car car) builder;
  final VoidCallback onOpen;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Glass(
          radius: 24,
          look: context.palette.hero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: height,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CarBox(layout: layout, builder: (context, car) => Stack(fit: StackFit.expand, children: builder(car))),
                      PositionedDirectional(bottom: 10, end: 10, child: LargerButton(onOpen)),
                    ],
                  ),
                ),
                if (child != null) ...[Divider(height: 1, color: context.palette.line), child!],
              ],
            ),
          ),
        ),
      );
}

/// The place in words, and what the movement on the picture means.
class FaultText extends StatelessWidget {
  const FaultText(this.fault, {super.key, this.brief = false});
  final Fault fault;

  /// without the shape of the signal and the note
  final bool brief;

  @override
  Widget build(BuildContext context) {
    final p = context.palette, fail = fault.fail, where = fault.place.text;
    final hot = p.dark ? const Color(0xFFFF7A5C) : const Color(0xFFCF3417);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(fault.place.name, style: context.text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
        if (where.isNotEmpty) Text(where, style: context.text.bodyMedium),
        const SizedBox(height: 11),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Tag(fail.label, color: hot),
            const SizedBox(width: 10),
            Expanded(child: Text(fail.meaning, style: context.text.bodySmall!.copyWith(height: 1.6))),
          ],
        ),
        if (!brief) ...[
          if (fail.electric) ...[const SizedBox(height: 12), _Signal(fail)],
          const SizedBox(height: 10),
          Text('المكان بسيارة عادية للتوضيح، ويختلف شوية حسب نوع سيارتك.', style: context.text.labelSmall!.copyWith(color: p.faint)),
        ],
      ],
    );
  }
}

/// The healthy signal and the faulty one, running from right to left like on a workshop screen.
class _Signal extends StatefulWidget {
  const _Signal(this.fail);
  final Fail fail;

  @override
  State<_Signal> createState() => _SignalState();
}

class _SignalState extends State<_Signal> with SingleTickerProviderStateMixin, InView {
  final _clock = ValueNotifier<double>(0);

  /// the time when it last began to move
  double _begun = 0;
  late final Ticker _ticker = createTicker((now) {
    final t = _begun + now.inMicroseconds / 1e6;
    if (t - _clock.value > .03) _clock.value = t;
    if (t - _begun > 15) _ticker.stop();
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    watchView();
    viewChanged();
  }

  @override
  void viewChanged() {
    if (!inView || Garage.still(context)) {
      _ticker.stop();
      return;
    }
    _begun = _clock.value;
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette, small = context.text.labelSmall!;
    Widget mark(Color c, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 14, height: 3, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
            const SizedBox(width: 6),
            Text(text, style: small),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            Text('شكل الإشارة (توضيح)', style: small.copyWith(color: p.ink2)),
            mark(p.dark ? const Color(0xFF4ADE9C) : const Color(0xFF0B9B66), 'الطبيعية'),
            mark(p.dark ? const Color(0xFFFF5A3C) : const Color(0xFFE03A1C), 'وية العطل'),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ColoredBox(
            color: p.tile,
            child: SizedBox(height: 62, width: double.infinity, child: RepaintBoundary(child: CustomPaint(painter: Trace(widget.fail, _clock, dark: p.dark)))),
          ),
        ),
      ],
    );
  }
}
