import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../car/fails.dart';
import '../../car/inside/contents.dart';
import '../../car/inside/links.dart';
import '../../car/inside/parts.dart';
import '../../car/inside/work.dart' show Bit, Inside;
import '../../car/shape.dart';
import '../../data/models.dart';
import '../lists_page.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/page.dart';
import 'car_page.dart';
import 'garage.dart';
import 'place_card.dart';
import 'showroom.dart';
import 'signs.dart';
import 'view.dart';

/// Opens a part on the whole screen. With [entry] the pieces of it that this code points to glow. It begins with the inner piece
/// number [piece] when one is given. [fromCar] is for whoever has just seen where the part is.
void openInside(BuildContext context, String id, {CodeEntry? entry, int? piece, bool fromCar = false}) => Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => InsidePage(id: id, entry: entry, piece: piece, fromCar: fromCar),
        settings: const RouteSettings(name: '/inside'),
      ),
    );

/// How many inner pieces a part has, in words.
String piecesCount(String id) => plural('|'.allMatches(contents[id]!).length + 1, 'جزء واحد', 'جزئين', 'أجزاء', 'جزء');

/// A long name without what stands in brackets, so that a title has room for it.
String _short(String name) => name.length < 19 ? name : name.replaceFirst(RegExp(r' \(.*\)$'), '');

/// The colour of whatever is suspected.
Color hotColour(Palette p) => p.dark ? const Color(0xFFFF7A5C) : const Color(0xFFCF3417);

enum _Look { closed, cut, apart }

/// One part from inside: cut open, taken apart, working, and with a name and an explanation for each piece of it.
class InsidePage extends StatefulWidget {
  const InsidePage({super.key, required this.id, this.entry, this.piece, this.fromCar = false});
  final String id;
  final CodeEntry? entry;
  final int? piece;
  final bool fromCar;

  @override
  State<InsidePage> createState() => _InsidePageState();
}

class _InsidePageState extends State<InsidePage> {
  final _view = GlobalKey<CarViewState>();
  Opened? _part;
  _Look _look = _Look.closed;
  bool _running = false, _begun = false;

  /// the inner piece in view
  late int? _picked = widget.piece;

  Fault? _fault;

  /// the pieces that the code points to, the most likely one first
  List<int> _suspects = const [];
  Timer? _opening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun) return;
    _begun = true;
    if (widget.entry case final entry?) _fault = Fault(AppScope.of(context).db, entry);
    if (Workshop.ready(widget.id) case final part?) return _come(part);
    Workshop.get(widget.id).then((part) {
      if (mounted) setState(() => _come(part));
    });
  }

  @override
  void dispose() {
    _opening?.cancel();
    super.dispose();
  }

  void _come(Opened part) {
    _part = part;
    if (_fault case final fault?) _suspects = suspectsOf(AppScope.of(context).db, part, fault);
    if (Garage.still(context) || _picked != null) {
      _look = _Look.cut;
    } else {
      // it is seen whole first, then it opens
      _opening = Timer(const Duration(milliseconds: 1300), () => setState(() => _look = _Look.cut));
    }
  }

  /// number of the part in the database that this one stands for, or -1
  late final int _at = () {
    final db = AppScope.of(context).db;
    return db.parts.indexWhere((p) => p.id == compOf(widget.id, (comp) => _codes(db.parts.indexWhere((p) => p.id == comp))));
  }();
  int _codes(int part) => AppScope.of(context).db.tables['generic']!.where((e) => e.comp == part).length;

  void _show(_Look look) {
    HapticFeedback.selectionClick();
    _opening?.cancel();
    setState(() {
      _look = look;
      if (look == _Look.closed) _picked = null;
    });
  }

  void _pick(int? bit) => setState(() {
        _picked = bit == _picked ? null : bit;
        if (_picked != null && _look == _Look.closed) {
          _opening?.cancel();
          _look = _Look.cut;
        }
      });

  bool _bad(int bit) => _suspects.contains(bit);

  Spot? _spot(Opened part) {
    final fault = _fault, picked = _picked;
    if (fault == null || _suspects.isEmpty || picked != null && !_bad(picked)) return null;
    final bit = picked ?? _suspects.first;
    return Spot([bit], label: part.bits[bit].name, fail: fault.fail, medium: fault.medium);
  }

  /// What runs through the part while it works.
  List<Flowing> _flows(Opened part) {
    if (!_running || _look == _Look.apart) return const [];
    final dark = context.palette.dark;
    return [
      for (final MapEntry(key: name, value: ways) in part.model.ways.entries)
        for (final way in ways)
          Flowing(
            smoothLine(way, way.length * 6),
            switch (Medium.values.asNameMap()[name]) { final m? => Signs.colourOf(m, dark), null => dark ? const Color(0xFFFFD166) : const Color(0xFFD98A00) },
            speed: name == 'wire' ? 90 : 52,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final part = _part, inside = insides[widget.id]!, p = context.palette, picked = _picked;
    return GlassPage(
      title: '${_short(inside.name)} من داخل',
      actions: [IconButton(tooltip: 'رجّع المشهد', onPressed: () => _view.currentState?.again(), icon: const Icon(Icons.center_focus_strong_rounded, size: 21))],
      under: PreferredSize(
        preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(19) + 42),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Seg(options: const [(_Look.closed, 'كاملة'), (_Look.cut, 'مقطوعة'), (_Look.apart, 'مفككة')], value: _look, onChanged: _show),
            ),
          ),
        ),
      ),
      body: Showroom(
        most: .44,
        view: part == null
            ? null
            : (cover) => CarView(
                  key: _view,
                  car: part,
                  free: true,
                  spot: _spot(part),
                  system: picked == null || _bad(picked) ? null : {picked},
                  closed: _look == _Look.closed,
                  apart: _look == _Look.apart ? 1 : 0,
                  running: _running,
                  flows: _flows(part),
                  marks: [
                    if (_look != _Look.closed)
                      for (final (i, b) in part.bits.indexed)
                        if (picked == null || picked == i || _bad(picked)) Mark(i, i + 1, b.name, color: _bad(i) ? hotColour(p) : null),
                  ],
                  onTap: (piece) => _pick(piece == null ? null : part.owner[piece]),
                  onPin: (n) => _pick(n - 1),
                  cover: cover,
                  label: '${inside.name} ثلاثي الأبعاد من داخل. حرّكه بإصبعك وكبّره بإصبعين.',
                ),
        panel: _panel(context, inside, part),
      ),
    );
  }

  Widget _panel(BuildContext context, Inside inside, Opened? part) {
    final text = context.text, p = context.palette, picked = _picked, fault = _fault;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (part != null && picked != null)
                _BitText(number: picked + 1, bit: part.bits[picked], bad: _bad(picked), onClose: () => _pick(null))
              else if (fault != null && part != null && _suspects.isNotEmpty) ...[
                Wrap(spacing: 9, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [CodeText(fault.entry.code, size: 16), Tag(fault.fail.label, color: hotColour(p))]),
                const SizedBox(height: 4),
                Text('هذا العطل غالباً من هذني، ابدي بالأول:', style: text.bodyMedium),
                for (final i in _suspects) SuspectRow(number: i + 1, bit: part.bits[i], onTap: () => _pick(i)),
              ] else ...[
                Text('شلون تشتغل', style: text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
                Text(inside.works, style: text.bodyMedium),
              ],
            ],
          ),
        ),
        if (part != null) _Bits(part: part, picked: picked, bad: _suspects, onPick: _pick),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _running = !_running),
                icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 21),
                label: Text(_running ? 'وقّفها' : 'شغّلها وشوف شلون تشتغل'),
              ),
              if (picked == null) ...[
                const SizedBox(height: 6),
                Text('شلون تفحصها', style: text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
                for (final c in inside.checks)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(padding: const EdgeInsetsDirectional.only(top: 3, end: 9), child: Icon(Icons.check_circle_outline_rounded, size: 17, color: p.accent)),
                        Expanded(child: Text(c, style: text.bodyMedium)),
                      ],
                    ),
                  ),
                if (widget.entry == null) ...[const SizedBox(height: 14), _more(context)],
                const SizedBox(height: 14),
                Text('الشكل للنوع الشائع من هذي القطعة، ويختلف شوية من شركة لشركة.', style: text.labelSmall),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// The way to the codes of the part, and to its place in the car.
  Widget _more(BuildContext context) {
    final part = _at < 0 ? null : AppScope.of(context).db.parts[_at], codes = part == null ? 0 : _codes(_at), kind = part == null ? pieceOf(widget.id) : null;
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [
        if (!widget.fromCar && (part == null ? kind != null : !part.id.startsWith('g_'))) OutlinedButton.icon(onPressed: () => openCar(context, part: part == null ? null : _at, kind: kind), icon: const Icon(Icons.place_outlined, size: 18), label: const Text('وين مكانها؟')),
        if (codes > 0) OutlinedButton.icon(onPressed: () => openPart(context, _at), icon: const Icon(Icons.format_list_bulleted_rounded, size: 18), label: Text('كوداتها (${thousands(codes)})')),
      ],
    );
  }
}

/// A piece that a code points to, with what goes wrong with it.
class SuspectRow extends StatelessWidget {
  const SuspectRow({super.key, required this.number, required this.bit, this.onTap});
  final int number;
  final Bit bit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsetsDirectional.only(top: 1, end: 11), child: BitNumber(number, color: hotColour(context.palette))),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bit.name, style: context.text.titleSmall),
                    Text(bit.trouble, style: context.text.bodySmall!.copyWith(height: 1.6)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// The number of an inner piece, as it stands beside the model.
class BitNumber extends StatelessWidget {
  const BitNumber(this.number, {super.key, this.color});
  final int number;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 23,
      height: 23,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color ?? p.tile, border: color == null ? Border.all(color: p.ink.withValues(alpha: .30), width: 1.1) : null),
      child: Text('$number', textScaler: TextScaler.noScaling, style: TextStyle(fontFamily: mono, fontSize: 12, height: 1.1, fontWeight: FontWeight.w600, color: color == null ? p.ink : (p.dark ? const Color(0xFF0B0D12) : Colors.white))),
    );
  }
}

/// All pieces of the part in one row.
class _Bits extends StatelessWidget {
  const _Bits({required this.part, required this.picked, required this.bad, required this.onPick});
  final Opened part;
  final int? picked;
  final List<int> bad;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 17),
          child: Row(
            children: [
              for (final (i, b) in part.bits.indexed)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 7),
                  child: Pill(
                    selected: picked == i,
                    onTap: () => onPick(i),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [BitNumber(i + 1, color: bad.contains(i) ? hotColour(context.palette) : null), const SizedBox(width: 8), Text(b.name)],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}

/// What an inner piece does and what goes wrong with it.
class _BitText extends StatelessWidget {
  const _BitText({required this.number, required this.bit, required this.bad, required this.onClose});
  final int number;
  final Bit bit;
  final bool bad;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final p = context.palette, small = context.text.labelMedium!;
    Widget say(IconData icon, Color color, String title, String words) => Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsetsDirectional.only(top: 1, end: 11), child: Icon(icon, size: 20, color: color)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(title, style: small.copyWith(color: color, fontWeight: FontWeight.w700)), Text(words, style: context.text.bodyMedium)],
                ),
              ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            BitNumber(number, color: bad ? hotColour(p) : null),
            const SizedBox(width: 10),
            Expanded(child: Text(bit.name, style: context.text.titleMedium!.copyWith(fontSize: 16, fontWeight: FontWeight.w700))),
            IconButton(tooltip: 'سد', visualDensity: VisualDensity.compact, onPressed: onClose, icon: const Icon(Icons.close_rounded, size: 20)),
          ],
        ),
        say(Icons.settings_suggest_rounded, p.accent, 'شغلها', bit.job),
        say(Icons.report_problem_rounded, hotColour(p), 'شنو يخرب بيها', bit.trouble),
      ],
    );
  }
}
