import 'package:material_ui/material_ui.dart';

import '../data/lamps.dart';
import '../data/models.dart';
import 'code_page.dart';
import 'lamp_picture.dart';
import 'scope.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/page.dart';

void openLamp(BuildContext context, Lamp lamp) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LampPage(lamp: lamp), settings: RouteSettings(name: '/lamp/${lamp.id}')));

/// The groups to choose from. Green and blue say the same: something is switched on.
enum _Group {
  all('الكل', 'اضغط على اللمبة الشاعلة بسيارتك.'),
  red('حمرة', 'الحمرة: شي مهم، لازم تعرفه قبل لا تكمّل السواقة.'),
  amber('صفرة', 'الصفرة: عطل أو تذكير. غالباً تگدر تسوق، بس لا تهملها.'),
  green('خضرة وزرگة', 'الخضرة والزرگة: شي شغال، مو عطل.');

  const _Group(this.label, this.line);
  final String label;
  final String line;

  bool has(LampLight light) => switch (this) {
    all => true,
    red => light == LampLight.red,
    amber => light == LampLight.amber,
    green => light == LampLight.green || light == LampLight.blue,
  };
}

/// Tab: the lamps of the dashboard, for those who see a light and have no code yet.
class LampsPage extends StatefulWidget {
  const LampsPage({super.key});

  @override
  State<LampsPage> createState() => _LampsPageState();
}

class _LampsPageState extends State<LampsPage> with SingleTickerProviderStateMixin {
  _Group _group = _Group.all;

  /// all lamps light up when the page opens, the way they do when the key is turned
  late final _key = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // the tab is built with the app, long before it is seen
    if (_key.value > 0 || _key.isAnimating || !TickerMode.valuesOf(context).enabled) return;
    MediaQuery.disableAnimationsOf(context) ? _key.value = 1 : _key.forward();
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = [for (final l in lamps) if (_group.has(l.light)) l];
    final scaler = MediaQuery.textScalerOf(context);
    return GlassPage(
      title: 'لمبات الطبلون',
      body: PageWidth(
        width: 860,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Rise(
                0,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Row(
                    children: [
                      for (final g in _Group.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: Pill(selected: _group == g, onTap: () => setState(() => _group = g), child: _GroupLabel(g)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Rise(1, child: Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 12), child: Text(_group.line, style: context.text.bodySmall!.copyWith(fontSize: 14)))),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid.builder(
                itemCount: shown.length,
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 104 * (1 + (scaler.scale(1) - 1) * .8).clamp(1, 2) + 16,
                  mainAxisSpacing: 9,
                  crossAxisSpacing: 9,
                  mainAxisExtent: 92 + scaler.scale(42),
                ),
                itemBuilder: (context, i) => _LampTile(key: ValueKey(shown[i].id), lamp: shown[i], order: i, run: _key),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Text('شكل الرسمة يختلف شوية من سيارة لسيارة. إذا اللمبة مو هنا، كتاب السيارة يشرحها.', style: context.text.bodySmall),
              ),
            ),
            SliverPadding(padding: listEnd(context)),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.group);
  final _Group group;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final light in switch (group) {
        _Group.all => const <LampLight>[],
        _Group.red => const [LampLight.red],
        _Group.amber => const [LampLight.amber],
        _Group.green => const [LampLight.green, LampLight.blue],
      })
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 6),
          child: Container(width: 9, height: 9, decoration: BoxDecoration(color: lampColor(light), shape: BoxShape.circle)),
        ),
      Text(group.label),
    ],
  );
}

class _LampTile extends StatelessWidget {
  const _LampTile({super.key, required this.lamp, required this.order, required this.run});
  final Lamp lamp;
  final int order;
  final Animation<double> run;

  @override
  Widget build(BuildContext context) {
    final from = .1 + .03 * order.clamp(0, 18);
    return Semantics(
      button: true,
      child: Glass(
        radius: 21,
        onTap: () => openLamp(context, lamp),
        padding: const EdgeInsets.fromLTRB(6, 10, 6, 5),
        child: Column(
          children: [
            Hero(
              tag: 'lamp ${lamp.id}',
              child: AnimatedBuilder(
                animation: run,
                builder: (context, _) => LampPlate(lamp, size: 72, lit: Interval(from, from + .3, curve: Curves.easeOut).transform(run.value)),
              ),
            ),
            Expanded(
              child: Center(
                child: Text(lamp.name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: context.text.titleSmall!.copyWith(fontSize: 13, height: 1.35)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One lamp: what it means, whether to go on driving, and the codes that go with it.
class LampPage extends StatefulWidget {
  const LampPage({super.key, required this.lamp});
  final Lamp lamp;

  @override
  State<LampPage> createState() => _LampPageState();
}

class _LampPageState extends State<LampPage> with SingleTickerProviderStateMixin {
  late final _flash = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  bool _blinks = false;

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  void _choose(bool blinks) {
    setState(() => _blinks = blinks);
    blinks && !MediaQuery.disableAnimationsOf(context) ? _flash.repeat() : _flash.reset();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final scope = AppScope.of(context);
    final lamp = widget.lamp;
    final tone = lamp.severity == null ? p.severity[0] : p.of(lamp.severity!);
    final codes = [for (final c in lamp.codes) ?scope.db.lookup(c, scope.make).entry];
    return GlassPage(
      title: 'لمبات الطبلون',
      body: PageWidth(
        child: ListView(
          padding: listEnd(context),
          children: [
            Rise(
              0,
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Block(
                  look: p.hero,
                  radius: 28,
                  glow: p.glow(lampColor(lamp.light)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Hero(
                            tag: 'lamp ${lamp.id}',
                            child: AnimatedBuilder(
                              animation: _flash,
                              // on for a little more than half of the time, like a real one
                              builder: (context, _) => LampPlate(lamp, size: 104, lit: _flash.value < .55 ? 1 : 0),
                            ),
                          ),
                          const SizedBox(width: 17),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(lamp.name, style: context.text.headlineSmall!.copyWith(height: 1.4)),
                                Text(
                                  switch (lamp.light) {
                                    LampLight.red => 'لمبة حمرة',
                                    LampLight.amber => 'لمبة صفرة',
                                    LampLight.green => 'لمبة خضرة: شي شغال، مو عطل',
                                    LampLight.blue => 'لمبة زرگة: شي شغال، مو عطل',
                                  },
                                  style: context.text.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (lamp.blink != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Seg(options: const [(false, 'شاعلة ثابتة'), (true, 'تغمز')], value: _blinks, onChanged: _choose),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (_blinks)
              Rise(
                1,
                child: Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: Block(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [Text('شنو يعني إذا تغمز؟', style: context.text.titleMedium), const SizedBox(height: 4), Text(lamp.blink!, style: context.text.bodyLarge)],
                    ),
                  ),
                ),
              )
            else ...[
              Rise(
                1,
                child: Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: Block(
                    tone: tone,
                    padding: const EdgeInsets.fromLTRB(13, 13, 16, 13),
                    child: Row(
                      children: [
                        IconTile(
                          switch (lamp.severity) {
                            null || Severity.low => Icons.check_circle_outline,
                            Severity.medium => Icons.error_outline,
                            Severity.high => Icons.warning_amber_rounded,
                            Severity.critical => Icons.dangerous_outlined,
                          },
                          color: tone,
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [Text('تگدر تسوق؟', style: context.text.bodySmall), Text(lamp.drive, style: context.text.titleMedium!.copyWith(color: tone, fontWeight: FontWeight.w700))],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Rise(2, child: const BlockTitle('شنو معناها؟')),
              Rise(3, child: Block(child: Text(lamp.meaning, style: context.text.bodyLarge))),
              Rise(4, child: const BlockTitle('شنو تسوي؟')),
              Rise(5, child: Block(child: Text(lamp.todo, style: context.text.bodyLarge))),
            ],
            if (codes.isNotEmpty) ...[
              Rise(6, child: const BlockTitle('كودات تجي وياها', note: 'الكود يحدد السبب. اقراه من السيارة وشوف ياهو منهم طلع.')),
              Rows(order: 7, children: [for (final e in codes) CodeTile(entry: e, note: e.isGeneric ? null : scope.db.tableName(e.table), onTap: () => openEntry(context, e))]),
            ],
          ],
        ),
      ),
    );
  }
}
